import {readFileSync} from 'node:fs';

const read = path => readFileSync(new URL('../' + path, import.meta.url), 'utf8');
const catalog = JSON.parse(read('functions/src/requests/production-packages.json'));
const groups = catalog.bereiche;
const packages = groups.flatMap(group => group.pakete);
const currency = new Intl.NumberFormat('de-DE', {
  style: 'currency', currency: 'EUR', minimumFractionDigits: 0, maximumFractionDigits: 2,
});
const line = value => String(value).replace(/[\\`*_<>]/g, '\\$&');
const price = p => p.preis === null ? 'Preis auf Anfrage' :
  [p.ab ? 'ab ' : '', currency.format(p.preis).replace(/\s/g, ' '), ' ', p.steuer].join('');
const rounds = value => ({'1': '1 Runde', '2': '2 Runden', '–': 'Wird im konkreten Angebot festgelegt.'})[value] ?? line(value);
const rows = [
  '# SKYDOWN · Leistungen und Preise',
  '',
  '<!-- Generiert aus dem Server-Katalog: node scripts/check_production_catalog_docs.mjs --print -->',
  '',
  `Katalogstand: **${catalog.stand}** · ${packages.length} Videopakete`,
  '',
  'Du suchst einen Dreh oder hast bereits Material? Wähle den passenden Einstieg. Vergleiche nicht nur den Preis, sondern auch, welche fertigen Fassungen und Korrekturen enthalten sind.',
  '',
  catalog.hinweis,
  '',
  '- [Dreh vor Ort](#dreh-vor-ort)',
  '- [Schnitt & Grading](#schnitt--grading)',
  '- [Was für alle Pakete gilt](#was-für-alle-pakete-gilt)',
  '- [So fragst du an](#so-fragst-du-an)',
  '',
];
for (const [mode, title, intro] of [
  ['Vor Ort', 'Dreh vor Ort', 'Für Musikvideo, Werbung, Recruiting oder Event. Die Zeit am Set ist nicht die gesamte Produktionszeit.'],
  ['Auf Distanz', 'Schnitt & Grading', 'Für Reels, Interviewfilm und Creator-/YouTube-Schnitt aus geliefertem Material. Die Rohmaterialdauer zählt über alle Kameras zusammen.'],
]) {
  rows.push(`## ${title}`, '', intro, '');
  for (const group of groups.filter(group => group.bereich === mode)) {
    rows.push(`### ${line(group.gruppe)}`, '');
    for (const p of group.pakete) {
      rows.push(`#### ${line(p.name)}`, '', `**${price(p)}**`, '',
        `- **Du bekommst:** ${line(p.lieferung)}`, `- **Umfang:** ${line(p.umfang)}`,
        `- **Korrekturen:** ${rounds(p.korrekturen)}`);
      if (p.hinweis) rows.push(`- **Wichtig:** ${line(p.hinweis)}`);
      rows.push('');
    }
  }
}
rows.push('## Was für alle Pakete gilt', '');
for (const item of catalog.inJedemPaket.filter(item => item.titel !== 'Preise'))
  rows.push(`- **${line(item.titel)}:** ${line(item.text)}`);
rows.push('', '## So fragst du an', '',
  '1. Wähle ein Paket und beschreibe dein Projekt, gewünschte Endfassungen und Wunschtermin.',
  '2. Beim Dreh ergänze Ort und Beteiligte; beim Schnitt die gesamten Rohminuten und die Kamerazahl. Es gibt keinen Datei-Upload in der Anfrage.',
  '3. Auf der [Website](https://www.skydown.de/produktion) bereitest du einen E-Mail-Entwurf vor und sendest ihn selbst. In einer App-Version mit nativer Anfrage bestätigt eine Referenz die Speicherung, nicht die Beauftragung.',
  '4. SKYDOWN klärt Machbarkeit und bestätigt Umfang und Endpreis im konkreten Angebot vor der Beauftragung. Die Anfrage reserviert keinen Termin und löst keine Zahlung aus.',
  '', 'Zurück zur [App-Anleitung](handbooks/de/nutzung.md).', '');

const expected = rows.join('\n');
const [mode, ...rest] = process.argv.slice(2);
if (rest.length || (mode !== undefined && mode !== '--print')) {
  throw new Error('Verwendung: node scripts/check_production_catalog_docs.mjs [--print]');
}
if (mode === '--print') {
  process.stdout.write(expected);
} else {
  if (read('docs/skydown-leistungen-und-preise.md') !== expected) {
    throw new Error('Leistungsübersicht weicht vom Katalog ab. Mit --print neu erzeugen und Diff prüfen.');
  }
  console.log(`Leistungsübersicht: ${packages.length} Pakete, Preise, Preisbasis, Lieferumfang und Korrekturen stimmen mit dem Server-Katalog überein.`);
}
