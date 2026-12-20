import {readFile,readdir,access} from 'node:fs/promises';
import {dirname,join,relative,resolve,extname} from 'node:path';
import {fileURLToPath} from 'node:url';
import assert from 'node:assert/strict';
const root = fileURLToPath(new URL('../site/',import.meta.url));
const read = path => readFile(path,'utf8');
const host = JSON.parse(await read(join(root,'../firebase.json'))).hosting;
assert.equal(host.public,'site');
const headers = new Map(host.headers.flatMap(group => group.headers.map(({key,value})=>[key,value])));
for (const rule of ["default-src 'none'", "frame-ancestors 'none'", "frame-src https://www.youtube-nocookie.com", "script-src 'self'", "base-uri 'none'"]) {
  assert(headers.get('Content-Security-Policy').split('; ').includes(rule), rule);
}
assert.equal(headers.get('X-Content-Type-Options'),'nosniff');
assert.equal(headers.get('Referrer-Policy'),'strict-origin-when-cross-origin');
const files = await readdir(root,{recursive:true,withFileTypes:true});
const sitemap = await read(join(root,'sitemap.xml'));
const urls = new Set([...sitemap.matchAll(/<loc>(.*?)<\/loc>/g)].map(m=>m[1]));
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
  if(!local.endsWith('.html'))continue;
  assert(!/<(?:iframe|style)\b|\son\w+=|\sstyle=|<(?:script|img|link|video)\b[^>]+(?:src|href)="(?:https?:)?\/\/(?!skydown-a6add\.web\.app)/i.test(content),local);
  for(const [tag] of content.matchAll(/<a\b[^>]*href="https:\/\/(?:open\.spotify\.com|www\.(?:youtube|instagram|tiktok)\.com)\/[^>]*>/g)){
    assert(/\brel="[^"]*\bnoreferrer\b/.test(tag),local+' – '+tag);
  }
  if (local.startsWith('filme/') && local.endsWith('.html')) {
    const data = JSON.parse(content.match(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/)[1]);
    const player = content.match(/data-video-id="([\w-]{11})"/);
    assert.equal(data['@type'], 'VideoObject', local);
    assert.equal(data.embedUrl, 'https://www.youtube-nocookie.com/embed/' + player[1], local);
    assert.equal(data.url, content.match(/rel="canonical" href="([^"]+)"/)[1], local);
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
  if(local==='links.html'){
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
    const [file,id]=value.split('#');
    const dest=file?resolve(dirname(path),file):path;
    assert(!relative(root,dest).startsWith('..'),value);
    await access(dest);
    if(id)assert((await read(dest)).includes('id="'+id+'"'),value);
    links++;
  }
  for(const [,json] of content.matchAll(/<script type="application\/ld\+json">([\s\S]*?)<\/script>/g)) JSON.parse(json);
  const url=content.match(/rel="canonical" href="([^"]+)"/)?.[1];
  if(!url)continue;
  assert(urls.delete(url),url);
  assert(content.includes('property="og:url" content="'+url+'"'),local);
  const card=content.match(/property="og:image" content="([^"]+)"/)?.[1];
  assert.equal(new URL(card).origin,new URL(url).origin);
  await access(join(root,new URL(card).pathname));
  assert(content.includes('name="twitter:image" content="'+card+'"'),local);
  cards++;
}
// Both entry points show the same qualifications at their own heading level.
const credentials = html => html.split('<!-- expertise:start -->')[1].split('<!-- expertise:end -->')[0]
  .replace(/<(\/?)(h[1-4])\b/g, '<$1heading');
const founder = credentials(await read(join(root,'profil.html')));
assert.equal(credentials(await read(join(root,'index.html'))),founder);
assert.equal([...founder.matchAll(/<li>/g)].length,7);
assert.equal(urls.size,0);
console.log({cards,localReferences:links});
