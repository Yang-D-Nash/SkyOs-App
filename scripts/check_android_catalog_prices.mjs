// Source checks only. Functional checks are the separately authorized JVM/emulator commands.
import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const root = 'androidApp/src/main/java/com/nash/skyos/';
const read = path => readFileSync(new URL(`../${root}${path}`, import.meta.url), 'utf8');
for (const file of ['model/catalog/MerchPriceEditing.kt', 'model/catalog/MerchPriceMutation.kt', 'model/catalog/MerchCategoryInput.kt',
  'data/MerchPriceEditorRepository.kt', 'ui/viewmodel/MerchPriceEditorViewModel.kt', 'ui/screen/MerchPriceEditorDialog.kt']) {
  const code = read(file);
  assert(code.split('\n').length <= 250 && !/^import (com\.google\.firebase|android\.net)/m.test(code), `Keep price contracts/state focused and infrastructure-free: ${file}`);
}
const gateway = read('data/FirestoreMerchPriceGateway.kt');
for (const fragment of ['Source.SERVER', 'hasPendingWrites()', 'removeAuthStateListener', 'tx.get(privateRef)', 'tx.get(it)',
  'tx.update(publicRef, publicUpdate)', 'tx.set(privateRef, privateUpdate)']) assert(gateway.includes(fragment), `Price transport contract missing: ${fragment}`);
assert(!/SetOptions\.merge|collection\("orders"\)/.test(gateway), 'Cleared nested costs must not reappear through merge; pricing never writes orders');
const policy = read('model/catalog/MerchPriceMutation.kt');
assert(policy.includes('actual.product == expected.product && actual.costs == expected.costs'), 'Protect complete public/private snapshots');
assert(policy.includes('old.filterKeys { it !in privateKeys }') && policy.includes('legacyPublicCostBackup'), 'Keep private costs out of public variants; preserve removed legacy values privately');
const category = read('ui/component/MerchCategoryMaintenance.kt');
assert(!category.includes('if (error == null) selected = null') && category.includes('if (selected?.id == original.id) {') &&
  category.includes('if (editorToken == submittedToken) selected = null'), 'Category closes only on a successful save for the same category and editor opening');
assert(category.includes('slug = slug') && category.includes('onUpload(id, uri)') && category.includes('summary.complete') && category.includes('CategoryReferenceSummary.needsHideConfirmation'), 'Soft visibility requires loaded reference orientation and explicit hide confirmation; no hard deletion');
assert(category.includes('role = Role.Switch') && category.includes('onCheckedChange = null') &&
  category.includes('ImeAction.Done') && category.includes('endEditing(); pickedFor = original.id'),
  'Category controls keep one accessible visibility action and explicit keyboard/picker handoff');
console.log('Android catalog price boundaries OK: exact amounts, SDK-free policy/state, CAS public/private transaction and explicit category confirmation. Static only.');
