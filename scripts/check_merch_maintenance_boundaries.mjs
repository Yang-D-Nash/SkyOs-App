// Targeted source inspection, not a functional/security test.
import {readFileSync} from 'node:fs';
const root = new URL('../androidApp/src/main/java/com/nash/skyos/', import.meta.url);
const files = {
  adapter: 'data/MerchCatalogMaintenanceRepository.kt',
  state: 'ui/viewmodel/MerchCatalogMaintenanceViewModel.kt',
  screen: 'ui/screen/MerchCatalogMaintenanceDialog.kt',
  guide: 'ui/component/MerchSizeGuideMaintenance.kt',
};
const sources = Object.fromEntries(Object.entries(files).map(([key, path]) => {
  const source = readFileSync(new URL(path, root), 'utf8');
  if (source.split('\n').length > 450) throw new Error(`${path}: exceeds focused-module budget`);
  return [key, source];
}));
for (const key of ['screen', 'guide']) {
  if (/import com\.google\.firebase|FirebaseFirestore|FirebaseStorage/.test(sources[key])) {
    throw new Error(`${files[key]}: infrastructure crossed presentation boundary`);
  }
}
for (const fragment of ['Source.SERVER', 'current.data == expected', 'auth.currentUser?.uid == uid',
  'originalIds.all', '"availableForSale", false', '"price", 0.0', 'sizeGuide.isValid']) {
  if (!sources.adapter.includes(fragment)) throw new Error(`Maintenance contract missing: ${fragment}`);
}
if (/"(?:unitCost|pricingPlan|minimumProfitAmount|variantCosts)"\s+to/.test(sources.adapter)) {
  throw new Error('Public maintenance adapter must not publish private pricing fields');
}
if (/\.delete\(/.test(sources.adapter)) throw new Error('Maintenance must archive instead of deleting products');
for (const fragment of ['if (active())', 'if (!active() || draft.busy', 'resetSizeGuide', 'removeUnsavedOption']) {
  if (!sources.state.includes(fragment)) throw new Error(`Account/draft contract missing: ${fragment}`);
}
console.log('Merch maintenance source boundaries OK; not runtime permission/payment or concurrency acceptance.');
