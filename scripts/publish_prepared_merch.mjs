// Operator-only publication of the reviewed 15-piece scope, while the store stays closed.
import {createRequire} from "node:module";
import path from "node:path";
const cliRoot = process.argv[2];
if (!cliRoot) throw new Error("Pass the firebase-tools package directory.");
const requireCLI = createRequire(path.join(cliRoot, "package.json"));
const {Command} = requireCLI("./lib/command.js");
const {requireAuth} = requireCLI("./lib/requireAuth.js");
const {Client} = requireCLI("./lib/apiv2.js");
const root = "projects/skydown-a6add/databases/(default)/documents";
const ids = ["main-hoodie", "main-sweatshirt", "main-snapback", "main-pants", "main-shorts",
  "main-t-shirt", "main-crop-top", "horizon-balloon-zip", "horizon-bomber", "horizon-pants",
  "horizon-sweatshirt", "horizon-hoodie", "horizon-t-shirt", "hentai-t-shirt", "hentai-hoodie"];
const num = (v) => Number(v?.doubleValue ?? v?.integerValue ?? NaN);
const command = new Command("operator:publish-prepared-merch").before(requireAuth).action(async () => {
  const client = new Client({urlPrefix: "https://firestore.googleapis.com", apiVersion: "v1"});
  const get = async (relative) => (await client.get(`/${root}/${relative}`)).body;
  const store = await get("appConfig/merchandiseStore");
  if (store.fields.isOpen?.booleanValue !== false ||
      store.fields.launchScope?.stringValue !== "de-stripe-15-v1") throw new Error("Unexpected live store state.");
  const commerce = await get("appConfig/commerceSettings");
  const p = commerce.fields.profitProtection?.mapValue?.fields || {};
  if (p.enabled?.booleanValue !== true || p.requireCostData?.booleanValue !== true ||
      num(p.paymentFeePercent) !== 5.5 || num(p.paymentFeeFixed) !== 0.35 ||
      num(p.domesticFulfillmentShippingCost) !== 7.5 || num(p.domesticFulfillmentAdditionalShippingCost) !== 4.5) {
    throw new Error("Approved planning configuration differs.");
  }
  const verify = (d) => ({verify: d.name, currentDocument: {updateTime: d.updateTime}});
  const writes = [verify(store), verify(commerce)];
  const update = (d, fields) => ({update: {name: d.name, fields},
    updateMask: {fieldPaths: Object.keys(fields)}, currentDocument: {updateTime: d.updateTime},
    updateTransforms: [{fieldPath: "updatedAt", setToServerValue: "REQUEST_TIME"}]});
  const categories = new Set();
  const skus = new Set();
  let variantCount = 0;
  for (const id of ids) {
    const product = await get(`merchandise/catalog-${id}`);
    const costs = await get(`merchandiseCosts/catalog-${id}`);
    const f = product.fields, c = costs.fields;
    if (f.source?.stringValue !== "manual" || f.isArchived?.booleanValue !== false ||
        f.fulfillmentProvider?.stringValue !== "manual" || f.currency?.stringValue !== "EUR" ||
        c.costCurrency?.stringValue !== "EUR" || !(num(f.price) > 0) || !(num(c.unitCost) > 0) ||
        num(c.minimumProfitAmount) !== 10 || !c.launchBudgetReference?.stringValue ||
        f.trackInventory?.booleanValue === true) throw new Error(`Unreviewed product state: ${id}`);
    const images = f.imageURLs?.arrayValue?.values || [];
    if (!images.some((v) => v.stringValue?.startsWith("https://"))) throw new Error(`Missing images: ${id}`);
    const category = f.categoryId?.stringValue;
    if (!["catalog-main", "catalog-horizon", "catalog-hentai"].includes(category)) throw new Error(`Unexpected category: ${id}`);
    categories.add(category);
    const variants = f.variants?.arrayValue?.values || [];
    if (!variants.length) throw new Error(`Missing variants: ${id}`);
    const variantIDs = new Set();
    for (const v of variants) {
      const x = v.mapValue.fields, sku = x.sku?.stringValue, variantID = x.id?.stringValue;
      if (!sku || skus.has(sku) || !variantID || variantIDs.has(variantID) ||
          !x.title?.stringValue || !x.color?.stringValue || !x.size?.stringValue ||
          x.currency?.stringValue !== "EUR" || !(num(x.price) > 0)) throw new Error(`Invalid variant: ${id}`);
      skus.add(sku); variantIDs.add(variantID);
      x.availableForSale = {booleanValue: true};
    }
    variantCount += variants.length;
    writes.push(verify(costs), update(product, {isVisibleInApp: {booleanValue: true}, available: {booleanValue: true},
      availableForSale: {booleanValue: true}, variants: {arrayValue: {values: variants}}}));
  }
  for (const id of categories) {
    const category = await get(`merchCategories/${id}`);
    writes.push(update(category, {isVisibleInApp: {booleanValue: true}}));
  }
  if (!process.argv.includes("--apply")) {
    console.log(JSON.stringify({preview: true, pieces: ids.length, categories: categories.size, variants: variantCount,
      storeWillRemainClosed: true, noCostReviewAcknowledgement: true}));
    return;
  }
  await client.post("/projects/skydown-a6add/databases/(default)/documents:commit", {writes});
  let verifiedVariants = 0;
  for (const id of ids) {
    const f = (await get(`merchandise/catalog-${id}`)).fields;
    const v = f.variants?.arrayValue?.values || [];
    if (["isVisibleInApp", "available", "availableForSale"].some((k) => f[k]?.booleanValue !== true) ||
        v.some((x) => x.mapValue.fields.availableForSale?.booleanValue !== true)) throw new Error(`Readback differs: ${id}`);
    verifiedVariants += v.length;
  }
  const after = (await get("appConfig/merchandiseStore")).fields;
  console.log(JSON.stringify({publishedPieces: ids.length, publishedCategories: categories.size,
    sellingVariants: verifiedVariants, storeOpen: after.isOpen?.booleanValue,
    ownerReviewConfirmed: after.launchCostsReviewed?.booleanValue, verified: true}));
});
try { await command.runner()({project: "skydown-a6add", nonInteractive: true, json: true}); }
catch (error) { console.error(error.message); process.exitCode = 1; }
