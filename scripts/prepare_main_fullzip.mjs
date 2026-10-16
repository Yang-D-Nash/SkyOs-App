// Explicit operator repair for one existing own-catalog draft. No sale or production.
// Uses the Firebase CLI's normal signed-in command/auth transport, never exports tokens.
import {createRequire} from "node:module";
import path from "node:path";

const cliRoot = process.argv[2];
if (!cliRoot) throw new Error("Pass the installed firebase-tools package directory.");
const requireCLI = createRequire(path.join(cliRoot, "package.json"));
const {Command} = requireCLI("./lib/command.js");
const {requireAuth} = requireCLI("./lib/requireAuth.js");
const {Client} = requireCLI("./lib/apiv2.js");
const project = "skydown-a6add";
const name = `projects/${project}/databases/(default)/documents/merchandise/catalog-main-full-zip`;
const str = (value) => ({stringValue: value});
const sizes = ["XS", "S", "M", "L", "XL", "2XL"];
const colors = ["Light Gray", "Grey Blue", "Red"];
const variants = colors.flatMap((color) => sizes.map((size) => {
  const suffix = `${color.toLowerCase().replaceAll(" ", "-")}-${size.toLowerCase()}`;
  return {mapValue: {fields: {
    id: str(`catalog-main-full-zip-${suffix}`), title: str(`${color} / ${size}`),
    size: str(size), color: str(color), sku: str(`22-MAIN-FULL-ZIP-${suffix.toUpperCase()}`),
    price: {doubleValue: 89.9}, currency: str("EUR"), availableForSale: {booleanValue: false},
  }}};
}));

const command = new Command("operator:prepare-main-fullzip")
    .before(requireAuth)
    .action(async () => {
      const client = new Client({urlPrefix: "https://firestore.googleapis.com", apiVersion: "v1"});
      const document = (await client.get(`/${name}`)).body;
      const f = document.fields || {};
      const existing = f.variants?.arrayValue?.values || [];
      if (existing.length) throw new Error("Variants already exist; refusing to overwrite owner edits.");
      const price = Number(f.price?.doubleValue ?? f.price?.integerValue);
      if (price !== 0 || f.sku?.stringValue !== "22-MAIN-FULL-ZIP" ||
          f.source?.stringValue !== "manual" || f.currency?.stringValue !== "EUR" ||
          ["isVisibleInApp", "available", "availableForSale"].some((k) => f[k]?.booleanValue !== false) ||
          f.isArchived?.booleanValue !== false || !document.updateTime) {
        throw new Error("Unexpected draft state; no write performed.");
      }
      const chartSizes = f.sizeGuide?.mapValue?.fields?.sizes?.arrayValue?.values?.map((v) => v.stringValue);
      if (JSON.stringify(chartSizes) !== JSON.stringify(sizes)) throw new Error("Size chart differs; no write performed.");
      await client.post(`/projects/${project}/databases/(default)/documents:commit`, {writes: [{
        update: {name, fields: {price: {doubleValue: 89.9}, variants: {arrayValue: {values: variants}}}},
        updateMask: {fieldPaths: ["price", "variants"]},
        currentDocument: {updateTime: document.updateTime},
        updateTransforms: [{fieldPath: "updatedAt", setToServerValue: "REQUEST_TIME"}],
      }]});
      const after = (await client.get(`/${name}`)).body.fields;
      const saved = after.variants?.arrayValue?.values || [];
      if (saved.length !== 18 || saved.some((v, i) =>
        JSON.stringify(v.mapValue.fields.sku) !== JSON.stringify(variants[i].mapValue.fields.sku) ||
        v.mapValue.fields.price?.doubleValue !== 89.9 ||
        v.mapValue.fields.availableForSale?.booleanValue !== false)) {
        throw new Error("Write submitted, but readback differs; inspect the draft before retrying.");
      }
      console.log(JSON.stringify({product: "catalog-main-full-zip", variants: saved.length,
        colors, sizes, price: 89.9, currency: "EUR", sellingEnabled: false, verified: true}));
    });

try {
  await command.runner()({project, nonInteractive: true, json: true});
} catch (error) {
  console.error(error.message);
  process.exitCode = 1;
}
