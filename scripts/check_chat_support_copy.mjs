// Offline resource/source inspection, not a chat, network, screenreader or visual test.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');
const keys = [
  ...['working', 'unavailable', 'no_results', 'empty', 'working_body', 'unavailable_body',
    'search_body', 'empty_body', 'more_body', 'clear_search', 'start', 'yesterday', 'blocked',
    'request_incoming', 'request_outgoing', 'draft', 'status_unknown', 'last_activity'].map(key => `chat.inbox.${key}`),
  ...['queue', 'assigned', 'contact', 'compact', 'team_body', 'contact_body'].map(key => `support.inbox.${key}`),
];
for (const locale of ['en', 'de']) {
  const swift = [...read(`Skydown App/${locale}.lproj/Localizable.strings`)
    .matchAll(/^"([^"]+)"\s*=\s*"((?:\\.|[^"\\])*)";/gm)];
  const android = [...read(`androidApp/src/main/res/${locale === 'en' ? 'values' : 'values-de'}/strings.xml`)
    .matchAll(/<string name="([^"]+)">([^<]*)<\/string>/g)];
  for (const key of keys) {
    const left = swift.filter(match => match[1] === key);
    const right = android.filter(match => match[1] === key.replaceAll('.', '_'));
    assert.equal(left.length, 1, `Missing/duplicate iOS copy: ${locale}/${key}`);
    assert.equal(right.length, 1, `Missing/duplicate Android copy: ${locale}/${key}`);
    assert.equal(JSON.parse(`"${left[0][2]}"`), right[0][2].replaceAll('&amp;', '&').replaceAll('%1$s', '%@'),
      `Copy differs across platforms: ${locale}/${key}`);
  }
}
for (const source of [read('Skydown App/Views/Music/StudioWorldStage.swift'),
  read('androidApp/src/main/java/com/nash/skyos/ui/screen/StudioWorldStage.kt')]) {
  assert(source.includes('hasPhotograph'), 'Studio must not reserve a full photo stage without a configured image');
  assert(!/URLSession|httpsCallable|addSnapshotListener|repeatForever|infiniteRepeatable/.test(source),
    'Studio remains presentation only, with no idle loop or new transport');
}
console.log('Chat/support copy: 24 DE/EN resources paired; Studio photo admission present. Static evidence only.');
