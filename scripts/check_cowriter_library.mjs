// Source contract for the Co-Writer library "Dein Gedächtnis" (Owner 04.12.2026).
// Static only: no Firestore, no app run, no visual or runtime acceptance.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {createRequire} from 'node:module';
const read = file => readFileSync(new URL(`../${file}`, import.meta.url), 'utf8');
const require = createRequire(import.meta.url);
const ios = 'Skydown App/';
const android = 'androidApp/src/main/java/com/nash/skyos/';

const pure = read('functions/src/songwriting/cowriter-library.js');
assert(!/require\((?!["']\.)/.test(pure), 'Library rules stay pure: no SDK or network modules');
const lib = require('../functions/src/songwriting/cowriter-library.js');
assert.equal(lib.libraryLimitFor('free'), 25);
assert.equal(lib.libraryLimitFor('creator'), 250);
assert.equal(lib.libraryLimitFor('studio'), 1000);
assert.equal(lib.libraryLimitFor('owner_unlimited'), null, 'Owner unlimited');
assert.equal(lib.libraryLimitFor('internal_team'), null, 'Crew unlimited');
const entries = Array.from({length: 20}, (_, i) => ({id: `e${i}`, type: 'text', title: `Nacht ${i}`,
  text: 'Regen über der Stadt '.repeat(40), tags: ['nacht'], updatedAt: Date.now()}));
const picked = lib.selectLibraryEntries(entries, {query: 'Hook über die Nacht'});
assert(picked.length <= lib.SELECT_MAX_ENTRIES, 'At most 6 entries per request');
assert(picked.reduce((sum, e) => sum + e.title.length + e.text.length, 0) <= lib.SELECT_MAX_CHARS, 'At most 6000 chars per request');
assert.equal(lib.selectLibraryEntries(entries, {query: 'Sommer Strand'}).length, 0, 'No unrelated entries in the prompt');
assert.equal(lib.normalizeLibraryEntry({text: 'x'.repeat(9000)}).text.length, lib.TEXT_MAX);

const handler = read('functions/src/songwriting/cowriter-handler.js');
assert(handler.includes('profileUpdate: isStyle') && handler.includes('request.useProfile || isStyle'),
  'Style analysis continues the existing profile instead of overwriting it');
assert(handler.includes('LIBRARY_SELECTION_POOL'), 'Selection reads a bounded pool of recent entries');
assert(read('functions/src/songwriting/cowriter-library-store.js').includes('runTransaction'), 'Creation counts in a transaction');
assert(!read('firestore.rules').includes('songwritingLibrary'), 'Library stays server-only (no client rule)');
const index = read('functions/index.js');
assert(index.includes('libraryStore: createCoWriterLibraryStore(') && index.includes('return await handler({uid, request: input, plan})'),
  'Library actions are wired with the account plan');

assert(read(ios + 'Services/AI/SongwritingCoWriterService.swift').includes('"useLibrary": useLibrary'), 'iOS sends useLibrary');
assert(read(android + 'data/SongwritingCoWriterClient.kt').includes('put("useLibrary", useLibrary)'), 'Android sends useLibrary');
assert(read(ios + 'Views/AI/CoWriter/SongwritingCoWriterView.swift').includes('SongwritingMemoryView(') &&
  read(android + 'ui/component/SongwritingCoWriterSheet.kt').includes('SongwritingMemorySheet('), 'Memory view on iOS and Android');
assert(read('docs/legal/privacy.md').includes('personal library'), 'Privacy text names the Co-Writer library');
console.log('Co-Writer library: pure limits (25/250/1000, owner/crew unlimited), bounded selection (6 entries / 6000 chars), profile continued not overwritten, server-only storage, memory view on both apps. Not runtime or visual acceptance.');
