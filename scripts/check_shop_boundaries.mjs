#!/usr/bin/env node
// Static architecture guard only: no app execution, network, database or test runner.
import {readFileSync, existsSync} from "node:fs";
import {fileURLToPath} from "node:url";
import path from "node:path";

const root = fileURLToPath(new URL("../", import.meta.url));
const modules = [
  "MerchCatalogAdminStore", "MerchCatalogAdminView", "ManualMerchOrdersView", "ManualMerchOrdersStore", "ManualMerchOrderCard",
  "ManualMerchFulfillmentEditor", "ManualMerchFulfillmentStore", "ManualMerchFulfillmentHistorySection", "MerchFinanceCSV", "MerchFinancialViews",
  "MerchAdminComponents", "MerchCategoryEditor", "MerchProductEditor", "MerchVariantEditor", "MerchEditorAreaPicker", "MerchVariantReleaseSection", "MerchStoreApprovalSection",
  "MerchPublicationReadiness", "MerchAdminPhotoUpload", "MerchAdminFormatting", "MerchEditorDiscardButton", "MerchCollectionImportView", "MerchSizeGuideView", "MerchSizeGuideEditor", "MerchPricingPlanner", "MerchRetailPriceProposalSection",
];
const violations = [];
const productWriter = readFileSync(path.join(root, "Skydown App/Services/Merchandise/MerchProductWriter.swift"), "utf8");
if (/\b(payload|savedPayload)\["(?:pricingPlan|costReference)"\]/.test(productWriter)) {
  violations.push("Merch pricing: private cost planning must never enter public merchandise payloads.");
}
const productModel = readFileSync(path.join(root, "Skydown App/Models/Merchandise/MerchandiseItem.swift"), "utf8");
const itemStart = productModel.indexOf("struct MerchandiseItem:");
const keysStart = productModel.indexOf("enum CodingKeys", itemStart);
if (/\b(pricingPlan|costReference)\b/.test(productModel.slice(keysStart, productModel.indexOf("    init(", keysStart)))) {
  violations.push("Merch pricing: private plan must not be included in customer Codable keys.");
}
for (const name of ["MerchCollectionSeed", "MerchColorwayPlan", "MerchSizeGuide", "MerchCollectionVariantDraft", "MerchPricingPlan", "MerchPriceCalculation", "MerchRetailPriceProposal"]) {
  const source = readFileSync(path.join(root, `Skydown App/Models/Merchandise/${name}.swift`), "utf8");
  if (source.split('\n').length > 150 || /^import (Firebase\w+|SwiftUI|UIKit)/m.test(source)) {
    violations.push(`${name}: keep the reviewed inventory independent of UI/database SDKs.`);
  }
}
// Static import-asset lint: no Firebase calls or application/test execution.
const seedSource = readFileSync(path.join(root, "Skydown App/Models/Merchandise/MerchCollectionSeed.swift"), "utf8");
const seedIDs = [...seedSource.matchAll(/\.init\(collectionID: "([a-z-]+)", key: "([a-z-]+)"/g)]
  .map((match) => `catalog-${match[1]}-${match[2]}`);
const retailSource = readFileSync(path.join(root, "Skydown App/Models/Merchandise/MerchRetailPriceProposal.swift"), "utf8");
const retailIDs = [...retailSource.matchAll(/case "(catalog-[a-z-]+)": grossMinor = ([0-9]+)/g)].map(match => match[1]);
if (retailIDs.length !== seedIDs.length || new Set(retailIDs).size !== retailIDs.length ||
    retailIDs.some(id => !seedIDs.includes(id))) {
  violations.push("Merch retail proposals: cover the complete own collection exactly once, without excluded templates.");
}
const manifest = JSON.parse(readFileSync(path.join(root, "Skydown App/Resources/merch-collection-mockups-20261016.json"), "utf8"));
const imageIDs = manifest.images.map((item) => item.pieceID);
if (manifest.schemaVersion !== 1 || new Set(imageIDs).size !== imageIDs.length ||
    imageIDs.length !== seedIDs.length || imageIDs.some((id) => !seedIDs.includes(id)) ||
    imageIDs.some((id) => id.includes("tangajoe"))) {
  violations.push("Merch import: preview coverage must match the current approved collection, without TANGAJOE.");
}
let importImageBytes = 0;
for (const item of manifest.images) {
  for (const side of ["front", "back"]) {
    const data = Buffer.from(item[side], "base64");
    importImageBytes += data.length;
    if (data.length > 250_000 || data[0] !== 0xff || data[1] !== 0xd8 ||
        data[data.length - 2] !== 0xff || data[data.length - 1] !== 0xd9) {
      violations.push(`Merch import: invalid or oversized JPEG ${item.pieceID}/${side}.`);
    }
  }
}
if (importImageBytes > 1_000_000) violations.push("Merch import: reviewed JPEG bundle exceeds its 1 MB budget.");
const guideManifest = JSON.parse(readFileSync(path.join(root, "Skydown App/Resources/merch-size-guides-20261016.json"), "utf8"));
const guideIDs = Object.keys(guideManifest.guides);
if (guideManifest.schemaVersion !== 1 || guideIDs.length !== seedIDs.length || guideIDs.some((id) => !seedIDs.includes(id))) {
  violations.push("Merch size guides: every approved Piece needs an explicit model chart.");
}
for (const [id, guide] of Object.entries(guideManifest.guides)) {
  if (guide.unit !== "cm" || !guide.sizes.length || !guide.rows.length ||
      new Set(guide.sizes).size !== guide.sizes.length ||
      guide.rows.some((row) => row.values.length !== guide.sizes.length ||
        row.values.some((value) => !/^[0-9]{1,3}([.,][0-9]{1,2})?(\s*[-–]\s*[0-9]{1,3}([.,][0-9]{1,2})?)?$/.test(value)))) {
    violations.push(`Merch size guides: malformed metric chart ${id}.`);
  }
}
for (const [file, budget] of [
  ['OrderView.swift', 200], ['OrdersOrderCard.swift', 330],
  ['OrdersOverviewComponents.swift', 150], ['OrdersDetailComponents.swift', 100],
]) {
  const source = readFileSync(path.join(root, 'Skydown App/Views/Orders', file), 'utf8');
  if (source.split('\n').length > budget || /^import Firebase\w+/m.test(source) || /\b(Firestore|Functions|URLSession)\s*\./.test(source)) {
    violations.push(`${file}: customer order presentation must stay focused and free of direct IO.`);
  }
}
const orderPresentation = readFileSync(path.join(root, 'Skydown App/Models/Order/OrderStatusPresentation.swift'), 'utf8');
for (const file of ['CartCheckoutRecovery.swift', 'HostedCheckoutReturnContext.swift']) {
  const source = readFileSync(path.join(root, 'Skydown App/Models/CartItem', file), 'utf8');
  if (source.split('\n').length > 100 || /^import (Firebase\w*|SwiftUI|UIKit)/m.test(source)) {
    violations.push(`${file}: keep checkout correlation/recovery independent of UI/database SDKs.`);
  }
}
if (orderPresentation.split('\n').length > 100 || /^import (Firebase\w+|SwiftUI|UIKit)/m.test(orderPresentation)) {
  violations.push('OrderStatusPresentation: keep display formatting SDK/UI independent.');
}
const costInput = readFileSync(path.join(root, 'Skydown App/Models/Order/ManualFulfillmentCostInput.swift'), 'utf8');
if (costInput.split('\n').length > 100 || /^import (Firebase\w+|SwiftUI|UIKit)/m.test(costInput)) {
  violations.push('ManualFulfillmentCostInput: keep amount validation focused and independent of UI/database SDKs.');
}
for (const name of ["MerchCatalogWriter", "MerchProductWriter", "MerchCatalogReader", "MerchCatalogVersion", "MerchCollectionSeedWriter", "MerchCollectionImageImporter", "MerchSizeGuideCatalog"]) {
  const relative = `Skydown App/Services/Merchandise/${name}.swift`;
  const source = readFileSync(path.join(root, relative), "utf8");
  if (source.trimEnd().split(/\r?\n/).length > 250) violations.push(`${relative}: exceeds the 250-line adapter budget.`);
  if (/^import (SwiftUI|UIKit|PhotosUI)/m.test(source)) violations.push(`${relative}: catalog persistence must not import presentation SDKs.`);
}
for (const relative of [
  "functions/src/payments/manual-fulfillment.js",
  "functions/src/payments/manual-fulfillment-handler.js",
  "functions/src/payments/catalog-variant.js",
  "functions/src/payments/profit-protection-readiness.js",
  "functions/src/payments/merch-launch-policy.js",
  "functions/src/payments/fulfillment-shipping-estimate.js",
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
  const presentation = ["MerchCatalogAdminView", "ManualMerchOrdersView", "ManualMerchOrderCard", "ManualMerchFulfillmentEditor", "ManualMerchFulfillmentHistorySection",
    "MerchFinancialViews", "MerchAdminComponents", "MerchCategoryEditor", "MerchProductEditor", "MerchVariantEditor", "MerchEditorAreaPicker", "MerchEditorDiscardButton", "MerchCollectionImportView", "MerchSizeGuideView", "MerchSizeGuideEditor", "MerchPricingPlanner", "MerchRetailPriceProposalSection"];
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
  "Skydown App/Views/Orders/OrdersOrderCard.swift",
  "androidApp/src/main/java/com/nash/skyos/ui/screen/OrderScreen.kt",
  "androidApp/src/main/java/com/nash/skyos/ui/component/OrdersOrderCard.kt",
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
