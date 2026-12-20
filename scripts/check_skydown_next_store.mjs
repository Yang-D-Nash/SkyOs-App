#!/usr/bin/env node
// Read-only handoff check. No store SDK, credentials, signing, or publishing.
import assert from 'node:assert/strict';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';

const args = process.argv.slice(2);
assert(args.length === 0 || (args.length === 1 && args[0] === '--require-ready'), 'Usage: node scripts/check_skydown_next_store.mjs [--require-ready]');

const readRelease = file => readFileSync(new URL('../docs/release/' + file, import.meta.url));

const draftFile = readRelease('skydown-next-store-metadata.json');
const draft = JSON.parse(draftFile);
const copyFingerprint = createHash('sha256').update(draftFile).digest('hex');
const evidence = JSON.parse(readRelease('skydown-next-store-evidence.json'));
const locales = ['de-DE', 'en-US'];
const platforms = ['apple', 'googlePlay'];
const requiredShots = ['home', 'music_artist', 'video', 'merch_detail'];
const limits = {
  appleSubtitle: 30, applePromotionalText: 170, appleKeywords: 100,
  playShortDescription: 80, description: 4000, releaseNotesDraft: 500,
};
const isText = value => typeof value === 'string' && value.trim().length > 0;
const isBuild = value => Number.isSafeInteger(value) && value > 0;
const isDate = value => isText(value) && Number.isFinite(Date.parse(value));
const isHash = value => typeof value === 'string' && /^[a-f0-9]{64}$/.test(value);
const isReviewed = value => isDate(value?.checkedAt) && isText(value?.reference);

assert(isText(draft.publicNameProposal) && [...draft.publicNameProposal].length <= 30, 'Invalid public name draft');
assert.equal(evidence.schemaVersion, 1);
for (const locale of locales) {
  for (const [field, max] of Object.entries(limits)) {
    const text = draft[locale]?.[field];
    assert(isText(text), locale + ': missing ' + field);
    const length = field === 'appleKeywords' ? Buffer.byteLength(text) : [...text].length;
    assert(length <= max, locale + ': ' + field + ' exceeds ' + max);
  }
}
assert(Array.isArray(draft.screenshots), 'Missing screenshot list');
const shots = new Set(draft.screenshots.map(shot => shot.screen));
assert.equal(shots.size, draft.screenshots.length, 'Duplicate screenshot motif');
for (const id of requiredShots) assert(shots.has(id), 'Missing core motif: ' + id);
for (const shot of draft.screenshots) {
  for (const locale of locales) assert(isText(shot[locale]), shot.screen + ': missing ' + locale);
}

const blockers = [];
const metadataReview = evidence.metadataReview;
if (!isReviewed(metadataReview) || metadataReview.copyFingerprint !== copyFingerprint ||
    !platforms.every(platform => {
      const fingerprint = evidence.platforms?.[platform]?.candidate?.sourceFingerprint;
      return isHash(fingerprint) && metadataReview.candidateFingerprints?.[platform] === fingerprint;
    })) {
  blockers.push('DE/EN-Listing am tatsächlichen Funktionsumfang abgleichen und freigeben.');
}

for (const platform of platforms) {
  const record = evidence.platforms?.[platform];
  assert(record && Array.isArray(record.captures), platform + ': invalid evidence');
  const { consoleCheck, candidate, publicDetailsReview, featureReview, imageReview, captures } = record;
  const pending = message => blockers.push(platform + ': ' + message);
  const consoleKnown = isReviewed(consoleCheck) && isBuild(consoleCheck.highestBuild) && isText(consoleCheck.track);
  const validCandidate = isText(candidate?.version) && isBuild(candidate.build) &&
    isHash(candidate.sourceFingerprint) && isText(candidate.buildEvidence);
  if (!consoleKnown) pending('Konsolenstand mit höchstem Build und Zielspur fehlt.');
  if (!validCandidate) pending('Zuordenbarer Releasekandidat und Buildnachweis fehlen.');
  if (consoleKnown && validCandidate && candidate.build <= consoleCheck.highestBuild) {
    pending('Buildnummer liegt nicht über dem dokumentierten Konsolenstand vor Kandidatenerstellung.');
  }
  if (!validCandidate || !isReviewed(publicDetailsReview) || publicDetailsReview.build !== candidate.build) {
    pending('Anbieterangaben, Support/Datenschutz und Store-Erklärungen nicht für diesen Build abgenommen.');
  }
  if (!validCandidate || !isReviewed(featureReview) || featureReview.build !== candidate.build) {
    pending('Feature-/Anbieterverfügbarkeit nicht für diesen Build abgenommen.');
  }
  const classes = Array.isArray(imageReview?.deviceClasses) ? imageReview.deviceClasses : [];
  if (!validCandidate || !isReviewed(imageReview) || imageReview.build !== candidate.build ||
      classes.length === 0 || !classes.every(isText) || new Set(classes).size !== classes.length) {
    pending('Bildabnahme und erforderliche Geräteklassen fehlen.');
  }
  const accepted = new Set();
  for (const capture of captures) {
    const key = [capture.locale, capture.deviceClass, capture.screen].join('/');
    const valid = validCandidate && locales.includes(capture.locale) && shots.has(capture.screen) &&
      isText(capture.deviceClass) && isText(capture.file) && isHash(capture.sha256) &&
      isBuild(capture.width) && isBuild(capture.height) && isReviewed(capture) &&
      capture.build === candidate.build && capture.sourceFingerprint === candidate.sourceFingerprint;
    if (!valid || accepted.has(key)) pending('Bildbeleg fehlt, ist doppelt oder passt nicht zum Kandidaten: ' + key);
    else accepted.add(key);
  }
  for (const device of classes) {
    for (const locale of locales) for (const shot of requiredShots) {
      if (!accepted.has([locale, device, shot].join('/'))) pending('Kernmotiv fehlt: ' + [locale, device, shot].join('/'));
    }
  }
}

console.log('DE/EN-Entwurf: Feldlängen und Bildmotive geprüft.');
console.log('DE/EN-Textfingerabdruck: ' + copyFingerprint);
console.log('Lokale Release-Nachweise vollständig: ' + (blockers.length === 0 ? 'ja' : 'nein'));
for (const blocker of blockers) console.log('- ' + blocker);
console.log('Keine Online-, Bilddatei- oder Funktionsprüfung; keine Upload- oder Veröffentlichungsfreigabe.');
if (blockers.length && args.includes('--require-ready')) process.exitCode = 2;
