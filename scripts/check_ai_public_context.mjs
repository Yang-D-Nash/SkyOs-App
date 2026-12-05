// Static contract only: the AI chat's public context reads selected public fields, never private ones.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const read = path => readFileSync(new URL(`../${path}`, import.meta.url), 'utf8');

const catalog = read('functions/src/ai/public-catalog-context.js');
const artists = read('functions/src/ai/public-artist-context.js');
const index = read('functions/index.js');

for (const [name, source] of [['catalog', catalog], ['artists', artists]]) {
  const selected = [...source.matchAll(/\[([^\]]*)\]/g)].map(m => m[1]).join(' ');
  for (const field of ['email', 'uploaderEmail', 'uploaderName', 'uploaderID', 'storagePath', 'downloadURL',
    'unitCost', 'variants', 'notes', 'supplier'])
    assert(!new RegExp(`"${field}"`).test(selected), `${name}: private field ${field} is never selected`);
  assert(/\.select\(/.test(source), `${name}: Firestore reads use an explicit field selection`);
  assert(/expires: Date\.now\(\) \+/.test(source), `${name}: reads are cached per instance`);
}
assert(catalog.includes('where("isPublic", "==", true)'), 'catalog: only public videos are read');
assert(catalog.includes('item.isArchived !== true') && catalog.includes('categoryVisible(item.categoryId)'),
  'catalog: shop visibility mirrors the app (archived, hidden categories)');
assert(index.includes('loadFaqSource("public_catalog"') && index.includes('catalogFacts'),
  'index: chat and FAQ receive the public catalog context');
console.log('AI public context checks passed');
