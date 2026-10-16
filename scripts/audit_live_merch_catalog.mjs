// Read-only public-catalog audit. No private costs, accounts, payments or orders are read.
import {readFile} from 'node:fs/promises';
const plan = JSON.parse(await readFile(new URL('../docs/assets/merch-colorway-capture-plan-20261016.json', import.meta.url), 'utf8'));
const root = 'https://firestore.googleapis.com/v1/projects/skydown-a6add/databases/(default)/documents';
const read = async (relative, fields) => {
  const query = new URLSearchParams();
  for (const field of fields) query.append('mask.fieldPaths', field);
  const response = await fetch(`${root}/${relative}?${query}`);
  if (!response.ok) throw new Error(`Public catalog read failed: ${response.status}`);
  return (await response.json()).fields;
};
const number = f => Number(f?.doubleValue ?? f?.integerValue ?? NaN);
const values = f => f?.arrayValue?.values || [];
const held = new Set(['catalog-main-full-zip', 'catalog-horizon-tank']);
const skus = new Set(), errors = [], rows = [];
for (const [id, expected] of Object.entries(plan)) {
  const f = await read(`merchandise/${id}`, ['name', 'price', 'currency', 'variants', 'sizeGuide',
    'imageURLs', 'available', 'availableForSale', 'isVisibleInApp', 'isArchived', 'categoryId']);
  const variants = values(f.variants).map(v => v.mapValue.fields);
  const colors = [...new Set(variants.map(v => v.color?.stringValue))];
  const sizes = [...new Set(variants.map(v => v.size?.stringValue))];
  const localIDs = new Set();
  for (const v of variants) {
    const sku = v.sku?.stringValue, variantID = v.id?.stringValue;
    if (!sku || skus.has(sku) || !variantID || localIDs.has(variantID)) errors.push(`${id}: SKU/ID`);
    skus.add(sku); localIDs.add(variantID);
    if (!(number(v.price) > 0) || v.currency?.stringValue !== 'EUR') errors.push(`${id}: variant price/currency`);
    if (!v.size?.stringValue || !expected.colors.includes(v.color?.stringValue)) errors.push(`${id}: variant selection`);
    const images = values(v.imageURLs).map(x => x.stringValue);
    if (images.length !== 2 || images.some(x => !x?.startsWith('https://firebasestorage.googleapis.com/'))) errors.push(`${id}: variant images`);
    if (v.availableForSale?.booleanValue !== !held.has(id)) errors.push(`${id}: variant sale state`);
  }
  if (!variants.length || colors.length !== expected.colors.length || expected.colors.some(c => !colors.includes(c))) errors.push(`${id}: color coverage`);
  if (variants.length !== colors.length * sizes.length) errors.push(`${id}: incomplete size/color matrix`);
  if (!(number(f.price) > 0) || f.currency?.stringValue !== 'EUR') errors.push(`${id}: retail price`);
  if (!f.sizeGuide?.mapValue?.fields) errors.push(`${id}: size guide`);
  if (f.isVisibleInApp?.booleanValue !== true || f.isArchived?.booleanValue !== false) errors.push(`${id}: visibility`);
  if (f.available?.booleanValue !== !held.has(id) || f.availableForSale?.booleanValue !== !held.has(id)) errors.push(`${id}: piece sale state`);
  rows.push({id, colors: colors.length, sizes: sizes.length, variants: variants.length,
    variantImages: variants.reduce((n, v) => n + values(v.imageURLs).length, 0),
    retail: number(f.price), visible: f.isVisibleInApp?.booleanValue, selling: f.availableForSale?.booleanValue});
}
for (const id of ['catalog-main', 'catalog-horizon', 'catalog-hentai']) {
  const c = await read(`merchCategories/${id}`, ['isVisibleInApp']);
  if (c.isVisibleInApp?.booleanValue !== true) errors.push(`${id}: hidden category`);
}
const store = await read('appConfig/merchandiseStore', ['isOpen', 'launchCostsReviewed', 'launchScope']);
console.log(JSON.stringify({rows, pieces: rows.length, colorways: rows.reduce((n, x) => n + x.colors, 0),
  variants: rows.reduce((n, x) => n + x.variants, 0), sellingPieces: rows.filter(x => x.selling).length,
  storeOpen: store.isOpen?.booleanValue, ownerReviewConfirmed: store.launchCostsReviewed?.booleanValue,
  errors, readOnly: true}, null, 2));
if (errors.length) process.exitCode = 1;
