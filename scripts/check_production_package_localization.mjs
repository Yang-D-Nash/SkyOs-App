#!/usr/bin/env node
// Static catalog/presentation contract only. No Firebase, simulator or live request.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';

const read = path => readFileSync(new URL('../' + path, import.meta.url), 'utf8');
const catalogBytes = read('functions/src/requests/production-packages.json');
const catalog = JSON.parse(catalogBytes);
const translations = read('shared/contracts/production-package-copy.json');
for (const path of ['Skydown App/Models/ProductionCalculator/production-package-copy.json',
  'androidApp/src/main/assets/production-package-copy.json']) assert.equal(read(path), translations);
const {version, catalogSha256, locales} = JSON.parse(translations);
assert.equal(version, catalog.stand);
assert.equal(catalogSha256, createHash('sha256').update(catalogBytes).digest('hex'),
  'Catalog changed: review every translated scope/price qualifier before refreshing the fingerprint.');
assert.deepEqual(Object.keys(locales).sort(), ['de','en','es','fr','it','ja','nl','pl','pt','tr']);

const required = {
  notice: catalog.hinweis,
  ...Object.fromEntries(['project','deliverables','date','location','participants','rawMinutes','cameraCount']
    .map((key,i) => ['field.' + key, [...catalog.anfrage.immer, ...catalog.anfrage.vorOrt, ...catalog.anfrage.aufDistanz][i]])),
};
for (const group of catalog.bereiche) {
  required['group.' + group.pakete[0].id] = group.gruppe;
  for (const pack of group.pakete) {
    for (const [key, value] of Object.entries({name:pack.name, scope:pack.umfang, delivery:pack.lieferung, note:pack.hinweis})) {
      if (value) required[`package.${pack.id}.${key}`] = value;
    }
    assert(['1', '2', '–', '1 gebündelte Runde'].includes(pack.korrekturen), 'Unhandled revision label');
    assert(['brutto', 'netto · B2B', ''].includes(pack.steuer), 'Unhandled price basis');
  }
}
catalog.inJedemPaket.forEach((c,i) => {
  required[`condition.${i}.title`] = c.titel;
  required[`condition.${i}.body`] = c.text;
});
const requiredUI = `heroKicker heroTitle heroBody close sent receiptBody overview unavailable conditions hideConditions
 loadError loadBody edit packages switchTitle exitTitle switchAction exitAction keep discardPending discardDraft
 onsite remote onsiteHint remoteHint youGet scope request requestNamed from onRequest gross net corrections
 correctionsPending correctionsGrouped review form send sending notConfirmed interrupted interruptedBody authError
 submitError required invalid whole reference`.trim().split(/\s+/);
const expected = [...Object.keys(required), ...requiredUI].sort();
assert.equal(new Set(expected).size, expected.length);
for (const [lang, words] of Object.entries(locales)) {
  assert.deepEqual(Object.keys(words).sort(), expected, lang);
  for (const [key, value] of Object.entries(words)) {
    assert.equal(typeof value, 'string', `${lang}/${key}`);
    assert(value.trim(), `${lang}/${key} is empty`);
    const formatted = ['corrections', 'requestNamed', 'reference'].includes(key);
    assert.equal((value.match(/\{value\}/g) ?? []).length, Number(formatted), `${lang}/${key} placeholder`);
  }
  const iosEntry = read(`Skydown App/${lang}.lproj/Localizable.strings`)
    .match(/"video\.production\.open" = "([^"]+)";/)?.[1];
  const androidEntry = read(`androidApp/src/main/res/${lang === 'en' ? 'values' : 'values-' + lang}/strings.xml`)
    .match(/<string name="video_production_open">([^<]+)<\/string>/)?.[1];
  assert(iosEntry && androidEntry === iosEntry, `${lang}: product entry actions differ`);
}
for (const [key, text] of Object.entries(required)) assert.equal(locales.de[key], text, key);

const ios = read('Skydown App/Views/ProductionCalculator/ProductionPackageView.swift');
const android = read('androidApp/src/main/java/com/nash/skyos/ui/screen/ProductionPackageSheet.kt');
for (const source of [ios, android]) {
  for (const key of ['sent', 'receiptBody', 'loadError', 'review', 'send', 'notConfirmed', 'onRequest']) {
    assert(source.includes(`copy["${key}"]`) || source.includes(`"${key}"`), key);
  }
  assert(source.includes('copy.format("requestNamed", label)'));
}
console.log(`10 locales × ${expected.length} presentation entries; 15 unchanged canonical package IDs/prices; parity, placeholders and draft wiring are separate from device/linguistic acceptance.`);
