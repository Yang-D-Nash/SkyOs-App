import { readFile, writeFile } from 'node:fs/promises';
const local = path => new URL('../' + path, import.meta.url);
const files = ['Skydown App/Models/ProductionCalculator', 'androidApp/src/main/assets', 'functions/src/requests'];
const copies = await Promise.all(files.map(path => readFile(local(path + '/production-packages.json'), 'utf8')));
if (new Set(copies).size !== 1) throw Error('Die Paketdateien unterscheiden sich.');
const data = JSON.parse(copies[0]);
const escape = value => String(value).replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;').replaceAll('"', '&quot;');
const currency = new Intl.NumberFormat('de-DE',{style:'currency',currency:'EUR',maximumFractionDigits:0});
const ids = new Set();
function priceLabel(p) {
  return p.preis === null ? 'Auf Anfrage' : (p.ab ? 'ab ' : '') + currency.format(p.preis);
}
function row(p, group) {
  if (!/^[a-z0-9-]+$/.test(p.id) || ids.has(p.id)) throw Error('Ungültige Paket-ID');
  ids.add(p.id);
  const price = priceLabel(p);
  const roundsPending = p.korrekturen === '–';
  const rounds = roundsPending ? 'Die Anzahl der Korrekturrunden vereinbaren wir im Angebot.' :
    ({'1':'Eine Korrekturrunde','2':'Zwei Korrekturrunden'}[p.korrekturen] ?? p.korrekturen);
  const fields = [...data.anfrage.immer, ...(group.bereich === 'Vor Ort' ? data.anfrage.vorOrt : data.anfrage.aufDistanz), 'Nutzung und Freigaben (optional)'];
  const subject = encodeURIComponent('Projektanfrage · ' + group.gruppe + ' · ' + p.name);
  const message = encodeURIComponent(['Hallo SKYDOWN,','','ich interessiere mich für das Paket „'+p.name+'“.','',...fields.map(f=>f+' – '),'','Viele Grüße'].join('\r\n'));
  return `<details id="paket-${p.id}" data-mode="${group.bereich === 'Vor Ort' ? 'set' : 'edit'}"><summary><strong>${escape(p.name)}</strong><span>${price} <small>${escape(p.steuer)}</small></span></summary>
        <div><ul role="list" class="deliverables">${[['Umfang',p.umfang],['Lieferung',p.lieferung],[roundsPending ? 'Korrekturen' : 'Feedback',rounds],['Hinweis',p.hinweis]].filter(([,line])=>line).map(([label,line])=>'<li><b>'+label+'</b> '+escape(line)+'</li>').join('')}</ul>
        <a aria-label="Paket anfragen – ${escape(p.name)}" aria-haspopup="dialog" class="studio-button request" href="mailto:${escape(data.anfrage.kontakt)}?subject=${subject}&amp;body=${message}">Paket anfragen ↗</a>
        <a class="studio-button" href="/paket/${p.id}">Paket in der App öffnen ↗</a>
        <span class="package-share" hidden><button type="button" class="copy-link">Paketlink kopieren</button><span role="status"></span></span></div></details>`;
}
const markup = `
      <div class="studio-section-head"><h2 id="price-title">Pakete &amp; Preise</h2><span>Stand ${escape(data.stand.split('-').reverse().join('.'))}</span></div>
      <p>${escape(data.hinweis)}</p>
      <p class="package-note">Ohne installierte App öffnet der Paketlink diese Preisübersicht im Browser.</p>
      <nav class="price-nav" aria-label="Zum Paketbereich">${[...new Set(data.bereiche.map(g => g.bereich))].map(mode =>
        `<div><h3>${mode === 'Vor Ort' ? 'Mit Dreh vor Ort' : 'Schnitt aus deinem Material'}</h3>${data.bereiche.filter(g => g.bereich === mode).map(g =>
          `<a href="#gruppe-${g.pakete[0].id}">${escape(g.gruppe)}<span aria-hidden="true">↓</span></a>`).join('')}</div>`).join('')}</nav>
      ${data.bereiche.map(g=>`<section id="gruppe-${g.pakete[0].id}" class="price-group"><h3><span class="kicker">${escape(g.bereich)}</span>${escape(g.gruppe)}</h3>
      <div>${g.pakete.map(p=>row(p,g)).join('\n')}</div></section>`).join('\n')}
      <details class="terms"><summary>Lieferung, Technik und Zusatzleistungen</summary>
      ${data.inJedemPaket.map(t=>`<p><strong>${escape(t.titel)}</strong> · ${escape(t.text)}</p>`).join('\n')}</details>
    `;
const target=local('site/produktion.html');
const page=await readFile(target,'utf8');
const parts=page.split(/<!-- packages:(?:start|end) -->/);
if(parts.length!==3) throw Error('Katalogmarkierung fehlt');
// A comparison entry uses the same price and tax basis as its linked package.
const packages = new Map(data.bereiche.flatMap(group => group.pakete.map(p => [p.id, p])));
const comparison = parts[0].replace(/<a href="#paket-([a-z0-9-]+)"><b>[^<]+<\/b>(?:<span class="level-price">[^<]+<\/span>)?<ul role="list" class="deliverables">/g,
  (_, id) => {
    const p = packages.get(id);
    if (!p) throw Error('Unbekannte Paketstufe ' + id);
    return `<a href="#paket-${id}"><b>${escape(p.name)}</b><span class="level-price">${priceLabel(p)} ${escape(p.steuer)}</span><ul role="list" class="deliverables">`;
  });
if ((comparison.match(/class="level-price"/g) ?? []).length !== 6) throw Error('Sechs Paketstufen erwartet');
const updated = comparison+'<!-- packages:start -->'+markup+'<!-- packages:end -->'+parts[2];
if(process.argv.includes('--write')) {
  await writeFile(target, updated);
} else if (page!==updated) throw Error('Website aktualisieren mit node scripts/sync_website_packages.mjs --write');
console.log(data.stand, data.bereiche.flatMap(g=>g.pakete).length, 'Pakete');

// Keep booking estimates in the static page and use the same tax labels as the price list.
const bookingFile = local('site/index.html');
const booking = await readFile(bookingFile,'utf8');
const nextBooking = booking.replace(/data-package="paket-([a-z0-9-]+)"(?: data-estimate="[^"]*")?/g, (_,id) => {
  const p = packages.get(id);
  if (!p) throw Error('Unbekanntes Anfragepaket '+id);
  const label = p.preis === null ? 'Individuelles Angebot für den Auftritt. Teile uns Datum, Ort und gewünschte Filmlänge mit.' :
    [p.name,priceLabel(p)+' '+p.steuer,p.umfang].join(' · ');
  return 'data-package="paket-'+id+'" data-estimate="'+escape(label)+'"';
});
if (nextBooking !== booking) {
  if (!process.argv.includes('--write')) throw Error('Preisangaben in der Anfrage mit --write aktualisieren');
  await writeFile(bookingFile,nextBooking);
}
