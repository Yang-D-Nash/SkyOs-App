import { createModuleGraph } from './website/module-graph.mjs';
import { createTimeline } from '../site/showcase/timeline.js';
import {readFile,readdir,access} from 'node:fs/promises';
import {basename,dirname,join,relative,resolve,extname} from 'node:path';
import {fileURLToPath} from 'node:url';
import assert from 'node:assert/strict';
const root = fileURLToPath(new URL('../site/',import.meta.url));
const read = path => readFile(path,'utf8');
const host = JSON.parse(await read(join(root,'../firebase.json'))).hosting;
assert.equal(host.public,'site');
assert.equal(host.cleanUrls,true);
for (const [source,destination] of Object.entries({
  '/index.html':'/', '/index':'/', '/impressum':'/imprint',
  '/legal/imprint':'/imprint', '/legal/privacy':'/privacy', '/legal/terms':'/terms',
  '/datenschutz':'/privacy', '/agb':'/terms'
})) {
  const rules = host.redirects.filter(rule=>rule.source===source);
  assert.deepEqual(rules,[{source,destination,type:301}],source+' – direkte Weiterleitung');
}
const headers = new Map(host.headers.flatMap(group => group.headers.map(({key,value})=>[key,value])));
for (const rule of ["default-src 'none'", "frame-ancestors 'none'", "frame-src https://www.youtube-nocookie.com", "script-src 'self'", "base-uri 'none'"]) {
  assert(headers.get('Content-Security-Policy').split('; ').includes(rule), rule);
}
assert.equal(headers.get('X-Content-Type-Options'),'nosniff');
assert.equal(headers.get('Referrer-Policy'),'strict-origin-when-cross-origin');
const files = await readdir(root,{recursive:true,withFileTypes:true});
const sitemap = await read(join(root,'sitemap.xml'));
const locations = [...sitemap.matchAll(/<loc>(.*?)<\/loc>/g)].map(m=>m[1]);
const urls = new Set(locations);
assert.equal(urls.size,locations.length,'Doppelte URL in sitemap.xml');
// The public site must switch origins as a unit. Support and legal pages stay outside the sitemap.
const origin = new URL(locations[0]).origin;
assert.equal(origin,'https://www.skydown.de','Primäre Website-Adresse');
const robots = await read(join(root,'robots.txt'));
assert.deepEqual([...robots.matchAll(/^Sitemap:\s*(\S+)/gim)].map(m=>m[1]),[origin+'/sitemap.xml'],'robots.txt');
const unlisted = new Set(['imprint.html','privacy.html','terms.html','support.html']);
function checkEntity(entity,page,local) {
  if (!entity || typeof entity!=='object') return;
  const type = entity['@type'];
  if (type==='Organization') {
    assert.equal(entity.url,origin+'/',local);
    if ('@id' in entity) assert.equal(entity['@id'],origin+'/#studio',local);
    if ('logo' in entity) assert.equal(entity.logo,origin+'/assets/skydown-logo.png',local);
  } else if (type==='Person') {
    if ('url' in entity) assert.equal(entity.url,origin+'/profil',local);
  } else if (type==='Service') {
    assert.equal(entity.url,page+'#preise',local);
  } else if (type==='ProfilePage') {
    assert.equal(entity.mainEntity?.url,page,local);
  } else if ('url' in entity || ['WebPage','CollectionPage','VideoObject'].includes(type)) {
    assert.equal(entity.url,page,local);
  }
  for (const child of Object.values(entity)) checkEntity(child,page,local);
}
const graph = createModuleGraph(root);
let cards=0,links=0;
for (const entry of files) {
  if(entry.isDirectory())continue;
  const path=join(entry.parentPath,entry.name);
  const local=relative(root,path);
  assert(entry.isFile(),local);
  assert(['.png','.jpg','.webp','.mp4','.ttf','.html','.css','.js','.xml'].includes(extname(local)) ||
    ['robots.txt','assets/license_inter.txt','assets/license_barlow_condensed.txt','assets/license_sedgwick_ave_display.txt'].includes(local),local);
  if(!/\.(html|css|js|xml)$/.test(local))continue;
  const content=await read(path);
  assert(!/mail\.google\.com|\/Users\/|\/Volumes\/|[?&]token=|BEGIN PRIVATE KEY|AIza[0-9A-Za-z_-]{35}/i.test(content),local);
  assert(!/skydown[\s_-]*[x×][\s_-]*22\b|22kyos-brand-mark\.png/i.test(content),local+' – veraltete App-Marke');
  await graph.inspect(local,content);
  if(!local.endsWith('.html'))continue;
  assert(!/<(?:iframe|style)\b|\son\w+=|\sstyle=/i.test(content),local);
  for (const [,value] of content.matchAll(/<(?:script|img|link|video)\b[^>]+?\s(?:src|href)=["']((?:https?:)?\/\/[^"']+)["']/gi)) {
    assert.equal(new URL(value,origin).origin,origin,local+' – '+value);
  }
  for (const [,url] of content.matchAll(/href="(https:\/\/apps\.apple\.com\/[^"]+)"/g)) {
    assert.equal(url,'https://apps.apple.com/de/app/skydown/id6761268946',local+' – SKYDOWN App Store');
  }
  assert(content.includes('assets/skydown-app.png" sizes="180x180"'),local+' – App-Icon');
  const structured = [...content.matchAll(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/g)].map(m=>JSON.parse(m[1]));
  for(const [tag] of content.matchAll(/<a\b[^>]*href="https:\/\/(?:open\.spotify\.com|www\.(?:youtube|instagram|tiktok)\.com)\/[^>]*>/g)){
    assert(/\brel="[^"]*\bnoreferrer\b/.test(tag),local+' – '+tag);
  }
  if (local.startsWith('filme/') && local.endsWith('.html')) {
    // The filmstrip, return link and enquiry must agree on every image and its order.
    const slug = local.slice('filme/'.length, -'.html'.length);
    const home = await read(join(root,'index.html'));
    const archive = await read(join(root,'arbeiten.html'));
    const source = home.match(new RegExp('<option value="' + slug + '" [^>]+>'))?.[0];
    const poster = source?.match(/data-poster="([^"]+)"/)?.[1];
    const labels = source?.match(/data-scenes="([^"]+)"/)?.[1].split('|');
    const shots = [...content.matchAll(/<img [^>]*src="\.\.\/([^"]+)"[^>]+data-scene="([^"]+)"/g)];
    assert.equal(shots.length,4,slug);
    assert.deepEqual(shots.map(shot=>shot[1]),[poster,...[0,1,2].map(n=>'assets/'+slug+'-'+n+'.webp')],slug);
    assert.deepEqual(shots.map(shot=>shot[2]),labels,slug);
    const article = archive.split('id="film-' + slug + '">')[1]?.split('</article>')[0] || '';
    const previews = [...article.matchAll(/<a href="([^"]+#bild-\d+)"[^>]*><img src="([^"]+)"[^>]*><span>([^<]+)<\/span>/g)];
    assert.deepEqual(previews.map(match => match.slice(1)), shots.slice(1).map((shot, i) =>
      [local + '#bild-' + (i + 2), shot[1], shot[2]]), 'Archivbilder und Filmgalerie: ' + slug);
    assert(content.includes('data-film="'+slug+'"') && archive.includes('id="film-'+slug+'"'),slug);
    assert.equal(content.includes('studio-player-portrait'),slug!=='zweifel',slug);
    const [data] = structured;
    const player = content.match(/data-video-id="([\w-]{11})"/);
    assert.equal(data['@type'], 'VideoObject', local);
    assert.equal(data.embedUrl, 'https://www.youtube-nocookie.com/embed/' + player[1], local);
    assert.equal(data.thumbnailUrl,origin+'/'+poster,local);
    assert(Number.isFinite(Date.parse(data.uploadDate)), local);
    assert.match(data.duration, /^PT[1-9]\d*S$/, local);
    const seconds = Number(data.duration.slice(2, -1));
    assert(content.includes(' · ' + Math.floor(seconds/60) + ':' + String(seconds%60).padStart(2,'0') + '</button>'), local);
  }
  if(local==='arbeiten.html'){
    const works = [...content.matchAll(/<article data-kind=/g)];
    const home = await read(join(root,'index.html'));
    assert(works.length > 0, 'Portfolio enthält Arbeiten');
    assert(home.includes('class="open-archive" href="arbeiten.html"') && home.includes('</svg>Alle Arbeiten ↗</a>'), 'Portfoliolink ohne Zähler');
  }
  if(local==='index.html'){
    // A cut must keep the player, credits and enquiry on the same project.
    assert(content.includes('<script type="module" src="showcase/showcase.js">'), 'Filmplayer als ES-Modul laden');
    const attr = (tag, name) => tag?.match(new RegExp('\\s' + name + '="([^"]+)"'))?.[1];
    const chapters = [...content.matchAll(/<article\b([^>]*\bdata-project="[^"]+"[^>]*)>([\s\S]*?)<\/article>/g)]
      .map(([,tag,part])=>({slug:attr(tag,'data-project'), first:Number(attr(tag,'data-start')), tag, part}));
    const video = content.match(/<video [^>]*class="reel-master"[^>]*>/)?.[0];
    const ruler = content.match(/class="edit-ruler">\s*(<input [^>]*>)/)?.[1];
    const timeline = createTimeline({
      starts:chapters.map(c=>c.first), lastFrame:Number(attr(ruler,'max')), fps:Number(attr(video,'data-fps')),
      columns:Number(attr(ruler,'data-columns')), rows:Number(attr(ruler,'data-rows'))
    });
    assert.equal(new Set(chapters.map(c=>c.slug)).size, chapters.length, 'Doppelte Projekt-ID');
    for (const [i,{slug,first,part,tag}] of chapters.entries()) {
      assert.match(slug,/^[a-z-]+$/);
      assert.equal(/\shidden\b/.test(tag), i !== 0, 'Startansicht ' + slug);
      assert.equal(timeline.chapter(first),i,slug);
      if (i) assert.equal(timeline.chapter(first-1),i-1,slug);
      const file = 'filme/' + slug + '.html';
      assert(part.includes('id="' + attr(tag,'aria-labelledby') + '"'), 'Filmtitel ' + slug);
      assert.equal(tag.includes('data-portrait'), (await read(join(root,file))).includes('studio-player-portrait'), slug);
      assert(part.includes('href="' + file + '"'), 'Credits ' + slug);
      const option = content.match(new RegExp('<option value="' + slug + '" [^>]+>'))?.[0];
      assert(attr(option, 'data-path'), 'Anfragereferenz ' + slug);
      assert(['Musikvideo','Livefilm'].includes(attr(option, 'data-kind')), 'Anfrageart ' + slug);
      assert(['16:9','9:16'].includes(attr(option, 'data-format')), 'Bildformat ' + slug);
      const player = part.match(/data-film="([\w-]{11})"/);
      assert(player && (await read(join(root,file))).includes('data-video-id="' + player[1] + '"'), 'Filmzuordnung ' + slug);
    }
    await access(join(root,'assets/studio-frames.webp'));
    const sleeves = [...content.matchAll(/class="sleeve" href="(filme\/[a-z-]+\.html)"/g)];
    const rows = [...content.matchAll(/<li id="track-([a-z-]+)" data-clip="([\w-]{11})"(?: data-portrait)?>([\s\S]*?)<\/li>/g)];
    assert(rows.length && rows.length === sleeves.length,'Songauswahl prüfen');
    for(const [i,[,slug,id,row]] of rows.entries()){
      const film = await read(join(root,sleeves[i][1]));
      assert.equal(sleeves[i][1], 'filme/'+slug+'.html');
      assert(film.includes('href="../index.html#track-'+slug+'"'), 'Rückweg zum Song fehlt – '+slug);
      const song = row.match(/href="(https:\/\/open\.spotify\.com\/track\/\w+)"/)?.[1];
      assert.equal(rows[i][0].includes('data-portrait'),film.includes('studio-player-portrait'),sleeves[i][1]);
      assert(song && film.includes(song) && film.includes('data-video-id="'+id+'"'),sleeves[i][1]);
    }
  }
  if(local==='merch.html'){
    // A detail zoom must show the same garment and side as the collection or homepage.
    const readPieces = html => [...html.matchAll(/<button [^>]*class="piece"[^>]*data-name="([^"]+)"[^>]*>([\s\S]*?)<\/button>/g)]
      .map(([,name,body]) => [name,[...body.matchAll(/<img [^>]*src="([^"]+)"/g)].map(match=>match[1])]);
    const entries = readPieces(content);
    const catalog = new Map(entries);
    assert.equal(catalog.size, entries.length, 'Doppelte Designs');
    assert(content.includes(catalog.size+' Designs in drei Kollektionen.'), 'Anzahl der Designs');
    for(const [name,photos] of catalog){
      assert.equal(photos.length,2,name);
      assert.match(photos[0],/^assets\/merch\/[\w-]+0\.webp$/,name);
      assert.equal(photos[1],photos[0].replace(/0\.webp$/,'1.webp'),name);
    }
    const home = await read(join(root,'index.html'));
    const picks = readPieces(home);
    assert.equal(picks.length,3,'Kollektionen auf der Startseite');
    for(const [name,photos] of picks) assert.deepEqual(photos,catalog.get(name),name);
    assert(home.includes('Alle '+catalog.size+' Designs ansehen'), 'Kataloglink auf der Startseite');
  }
  if(local==='links.html'){
    const nav = content.match(/<nav class="channel-jump"[^>]*>([\s\S]*?)<\/nav>/)?.[1];
    const channelIds = [...nav.matchAll(/href="#([a-z-]+)"/g)].map(m=>m[1]);
    const panels = [...content.matchAll(/<section class="network-row" id="([^"]+)"[^>]*>([\s\S]*?)<\/section>/g)];
    assert(channelIds.length>0 && channelIds.length===new Set(channelIds).size,'Kanalauswahl fehlt oder ist doppelt');
    assert.deepEqual(panels.map(m=>m[1]),channelIds,'Reihenfolge der Kanalbilder und Links');
    for (const [,id,html] of panels) {
      assert(html.includes('id="name-'+id+'"') && html.includes('class="channel-cover"'),id);
      assert(html.includes('class="native-share"') && html.includes('class="copy-link"'),id);
      assert.match(html,/class="handles">[\s\S]*?href="https:\/\//,id);
    }
    const tracks = html=>[...html.matchAll(/href="(https:\/\/open\.spotify\.com\/track\/[^"]+)"/g)].map(m=>m[1]).sort();
    assert.deepEqual(tracks(content), tracks(await read(join(root,'index.html'))));
    for(const [,row] of content.matchAll(/<div class="release">([\s\S]*?)<\/div>/g)){
      const film = row.match(/href="(filme\/[a-z-]+\.html)"/)?.[1];
      assert(film,'Film fehlt');
      assert.deepEqual(tracks(row),tracks(await read(join(root,film))),film);
    }
  }
  const ids = [...content.matchAll(/\sid="([^"]+)"/g)].map(m=>m[1]);
  assert.equal(new Set(ids).size, ids.length, local + ' – doppelte ID');
  if(local === 'produktion.html'){
    const packages = ids.filter(id=>id.startsWith('paket-'));
    const requests = [...content.matchAll(/class="studio-button request" href="([^"]+)"/g)];
    assert(packages.length && packages.length === requests.length, 'Paketlinks prüfen');
    for(const [,href] of requests){
      const mail = new URL(href.replaceAll('&amp;', '&'));
      assert.equal(mail.protocol,'mailto:');
      assert.equal(mail.pathname,'skydownent@gmail.com');
      assert.deepEqual([...mail.searchParams.keys()],['subject','body']);
      assert(!/[\r\n]/.test(mail.searchParams.get('subject')), 'Betreff prüfen');
    }
  }
  for(const [,value] of content.matchAll(/(?:href|src|data-path|data-mobile)="([^"]+)"/g)){
    if(/^(https:|mailto:|tel:)/.test(value)) continue;
    const packageRoute = value.match(/^\/paket\/([a-z0-9][a-z0-9-]{0,62})$/);
    if (packageRoute) {
      assert(local === 'produktion.html' && ids.includes('paket-' + packageRoute[1]), value);
      assert(host.redirects.some(rule => rule.regex === '^/paket/([a-z0-9][a-z0-9-]{0,62})$' &&
        rule.destination === '/produktion?paket=:1' && rule.type === 302), 'Paket-Webfallback fehlt');
      links++;
      continue;
    }
    const [file,id]=(value === '/anfrage' ? relative(dirname(path), join(root,'anfrage.html')) : value).split('#');
    const dest=file?resolve(dirname(path),file):path;
    assert(!relative(root,dest).startsWith('..'),value);
    await access(dest);
    if (id && /^bild-[1-4]$/.test(id) && local === 'arbeiten.html' && /^filme\/[a-z-]+\.html$/.test(file)) {
      const film = await read(dest);
      const scenes = [...film.matchAll(/<img [^>]*data-scene="([^"]+)"/g)];
      assert(film.includes('src="../portfolio/frames.js"') && scenes[Number(id.slice(5))-1],value);
    } else if(id)assert((await read(dest)).includes('id="'+id+'"'),value);
    links++;
  }
  const url = origin+'/'+(local==='index.html'?'':local.slice(0,-5));
  const canonicals = [...content.matchAll(/rel="canonical" href="([^"]+)"/g)].map(m=>m[1]);
  if (unlisted.has(local) && !canonicals.length) continue;
  assert.deepEqual(canonicals,[url],local+' – Canonical');
  assert(urls.delete(url),local+' – '+url+' fehlt in sitemap.xml');
  assert(structured.length,local+' – JSON-LD fehlt');
  for (const entity of structured) checkEntity(entity,url,local);
  if (['arbeiten.html','standard.html','produktion.html'].includes(local)) {
    const [data] = structured;
    assert.equal(data.url, url, local);
    assert.equal(data.description, content.match(/<meta name="description" content="([^"]+)"/)[1], local);
    assert(!data.description.includes('PDF zum Download'), local);
    for (const key of ['og:description','twitter:description']) {
      assert(content.includes(key+'" content="'+data.description+'"'), local+' – '+key);
    }
  }
  const image = ['arbeiten.html','standard.html'].includes(local) ? 'produktion' : basename(local,'.html');
  const card = origin+(local === 'anfrage.html' ? '/assets/crumble-anfrage.jpg' : '/assets/social/'+image+'.jpg');
  for (const [name,expected] of [['og:url',url],['og:image',card],['twitter:image',card]]) {
    const values = [...content.matchAll(/<meta (?:name|property)="([^"]+)" content="([^"]+)"/g)]
      .filter(m=>m[1]===name).map(m=>m[2]);
    assert.deepEqual(values,[expected],local+' – '+name);
  }
  await access(join(root,new URL(card).pathname));
  cards++;
}
// Both entry points show the same qualifications at their own heading level.
const credentials = html => html.split('<!-- expertise:start -->')[1].split('<!-- expertise:end -->')[0]
  .replace(/<(\/?)(h[1-4])\b/g, '<$1heading');
const founder = credentials(await read(join(root,'profil.html')));
assert.equal(credentials(await read(join(root,'index.html'))),founder);
assert.equal([...founder.matchAll(/<li>/g)].length,7);
assert.equal(urls.size,0);
console.log({cards,localReferences:links,scripts:graph.verify()});
