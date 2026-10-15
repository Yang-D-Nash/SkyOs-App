#!/usr/bin/env node
// Static architecture guard only: no app execution, network, database or test runner.
import {readFileSync, existsSync} from "node:fs";
import {fileURLToPath} from "node:url";
import path from "node:path";

const root = fileURLToPath(new URL("../", import.meta.url));
const modules = [
  "MerchCatalogAdminStore", "MerchCatalogAdminView", "ManualMerchOrdersView", "ManualMerchOrdersStore",
  "ManualMerchFulfillmentEditor", "ManualMerchFulfillmentStore", "MerchFinanceCSV", "MerchFinancialViews",
  "MerchAdminComponents", "MerchCategoryEditor", "MerchProductEditor",
  "MerchPublicationReadiness", "MerchAdminPhotoUpload", "MerchAdminFormatting", "MerchEditorDiscardButton",
];
const violations = [];
for (const name of ["MerchCatalogWriter", "MerchProductWriter", "MerchCatalogReader", "MerchCatalogVersion"]) {
  const relative = `Skydown App/Services/Merchandise/${name}.swift`;
  const source = readFileSync(path.join(root, relative), "utf8");
  if (source.trimEnd().split(/\r?\n/).length > 250) violations.push(`${relative}: exceeds the 250-line adapter budget.`);
  if (/^import (SwiftUI|UIKit|PhotosUI)/m.test(source)) violations.push(`${relative}: catalog persistence must not import presentation SDKs.`);
}
for (const relative of [
  "functions/src/payments/manual-fulfillment.js",
  "functions/src/payments/manual-fulfillment-handler.js",
  "functions/src/payments/catalog-variant.js",
]) {
  const source = readFileSync(path.join(root, relative), "utf8");
  if (source.trimEnd().split(/\r?\n/).length > 250) violations.push(`${relative}: exceeds the 250-line backend module budget.`);
  if (/require\(["']firebase-admin["']\)/.test(source)) violations.push(`${relative}: inject database infrastructure rather than initializing global Admin SDK state.`);
}
for (const name of modules) {
  const relative = `Skydown App/Views/Shop/${name}.swift`;
  const source = readFileSync(path.join(root, relative), "utf8");
  const lines = source.trimEnd().split(/\r?\n/).length;
  if (lines > 450) violations.push(`${relative}: ${lines} lines exceeds the 450-line module budget; split responsibilities.`);
  const permitsStorage = name === "MerchAdminPhotoUpload";
  const permitsFirestore = false;
  if (name === "MerchCatalogAdminStore" && /\b(setData|updateData|runTransaction|delete)\s*\(/.test(source.replace(/func delete\(/g, "func removeCategory("))) {
    violations.push(`${relative}: catalog writes belong in the injected writer, not the observable store.`);
  }
  if (["MerchCatalogAdminStore", "ManualMerchOrdersStore", "ManualMerchFulfillmentStore"].includes(name) && /FirebaseFirestore|FirebaseFunctions|DocumentSnapshot|ListenerRegistration|\bQuery\b/.test(source)) {
    violations.push(`${relative}: order state must use the listing contract, not Firestore SDK types.`);
  }
  const presentation = ["MerchCatalogAdminView", "ManualMerchOrdersView", "ManualMerchFulfillmentEditor",
    "MerchFinancialViews", "MerchAdminComponents", "MerchCategoryEditor", "MerchProductEditor", "MerchEditorDiscardButton"];
  if (presentation.includes(name) && /^import Firebase\w+/m.test(source)) {
    violations.push(`${relative}: presentation must not import Firebase; bind feature state instead.`);
  }
  if (["MerchPublicationReadiness", "MerchAdminFormatting"].includes(name) && /^import (Firebase\w+|SwiftUI|UIKit|PhotosUI)/m.test(source)) {
    violations.push(`${relative}: domain/formatting helpers must stay independent of UI and Firebase SDK imports.`);
  }
  if (!permitsStorage && /\bStorage\.storage\s*\(/.test(source)) violations.push(`${relative}: storage writes belong in the upload adapter.`);
  if (!permitsFirestore && /\bFirestore\.firestore\s*\(/.test(source)) violations.push(`${relative}: database access belongs in the catalog/order adapters.`);
  if (/\bFunctions\.functions\s*\(/.test(source)) violations.push(`${relative}: callable IO belongs in the fulfillment repository.`);
  if (/\bURLSession\b/.test(source) && name !== "MerchAdminPhotoUpload") violations.push(`${relative}: direct HTTP access is not an editor responsibility.`);
}
for (const relative of [
  "Skydown App/Services/Merchandise/PublicShopifyCatalogService.swift",
  "Skydown App/Services/Merchandise/ShopifyAdminSettingsStore.swift",
  "Skydown App/Services/Merchandise/ShopifyMerchSyncService.swift",
  "androidApp/src/main/java/com/nash/skyos/data/ShopifyPublicCatalogClient.kt",
  "androidApp/src/main/java/com/nash/skyos/data/ShopifyAdminSettingsRepository.kt",
  "androidApp/src/main/java/com/nash/skyos/data/ShopifyMerchSyncClient.kt",
]) {
  if (existsSync(path.join(root, relative))) violations.push(`${relative}: retired provider module must not be restored without an explicit architecture decision.`);
}
for (const relative of [
  "Skydown App/Views/Settings/SettingsView.swift",
  "androidApp/src/main/java/com/nash/skyos/ui/viewmodel/SettingsViewModel.kt",
  "androidApp/src/main/java/com/nash/skyos/ui/model/SettingsUiState.kt",
  "androidApp/src/main/java/com/nash/skyos/ui/screen/SettingsScreen.kt",
  "androidApp/src/main/java/com/nash/skyos/data/AppContainer.kt",
]) {
  const source = readFileSync(path.join(root, relative), "utf8");
  if (/shopify/i.test(source)) violations.push(`${relative}: active app settings/container must not depend on the retired provider.`);
}
for (const relative of [
  "Skydown App/Views/Orders/OrderView.swift",
  "androidApp/src/main/java/com/nash/skyos/ui/screen/OrderScreen.kt",
]) {
  const source = readFileSync(path.join(root, relative), "utf8");
  if (/onConfirmPayment|onToggleCompleted|onDelete|showingDeleteAlert|orderToDelete/.test(source)) {
    violations.push(`${relative}: retired direct order-mutation UI callbacks must not return.`);
  }
}
const backendSource = readFileSync(path.join(root, "functions/index.js"), "utf8");
const catalogModel = readFileSync(path.join(root, "Skydown App/Models/MerchCatalogEvent.swift"), "utf8");
if (/^import (Firebase\w+|SwiftUI|UIKit)/m.test(catalogModel)) {
  violations.push("MerchCatalogEvent: catalog events and private cost records must remain SDK-independent.");
}
const fulfillmentModel = readFileSync(path.join(root, "Skydown App/Models/Order/ManualMerchFulfillment.swift"), "utf8");
if (/^import (Firebase\w+|SwiftUI|UIKit)/m.test(fulfillmentModel)) {
  violations.push("ManualMerchFulfillment: domain records must remain independent of database/UI SDKs.");
}
const fulfillmentRepository = readFileSync(path.join(root, "Skydown App/Services/Order/ManualMerchFulfillmentRepository.swift"), "utf8");
if (fulfillmentRepository.trimEnd().split(/\r?\n/).length > 250) {
  violations.push("ManualMerchFulfillmentRepository: exceeds the 250-line adapter budget.");
}
const orderPage = readFileSync(path.join(root, "Skydown App/Models/Order/ManualMerchOrderPage.swift"), "utf8");
if (/^import (Firebase\w+|SwiftUI|UIKit)/m.test(orderPage)) {
  violations.push("ManualMerchOrderPage: order page/cursor models must not import platform database or UI SDKs.");
}
const orderRepository = readFileSync(path.join(root, "Skydown App/Services/Order/ManualMerchOrderRepository.swift"), "utf8");
if (orderRepository.trimEnd().split(/\r?\n/).length > 250) {
  violations.push("ManualMerchOrderRepository: split responsibilities before exceeding 250 lines.");
}
for (const retiredSymbol of ["shopifyGraphqlRequest", "shopifyStorefrontGraphqlRequest", "createShopifyOrder",
  "runShopifyMerchSync", "loadShopifyAdminConfig", "loadShopifyAdminToken", "SHOPIFY_ADMIN_ACCESS_TOKEN",
  "SHOPIFY_STOREFRONT_PRODUCTS_QUERY", "requiresShopifySubmission"]) {
  if (backendSource.includes(retiredSymbol)) {
    violations.push(`functions/index.js: retired integration symbol ${retiredSymbol} must not return.`);
  }
}
if (violations.length) {
  console.error(violations.join("\n"));
  process.exitCode = 1;
} else {
  console.log("Shop static boundaries OK: module size, adapter placement, retired catalog network guard. Not a build or functional/security test.");
}
