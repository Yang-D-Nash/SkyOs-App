"use strict";

const LAUNCH_SCOPE = "de-stripe-15-v1";
const ALLOWED_PRODUCTS = new Set([
  "main-hoodie", "main-sweatshirt", "main-snapback", "main-pants",
  "main-shorts", "main-t-shirt", "main-crop-top", "horizon-balloon-zip",
  "horizon-bomber", "horizon-pants", "horizon-sweatshirt",
  "horizon-hoodie", "horizon-t-shirt", "hentai-t-shirt", "hentai-hoodie",
].map((id) => `catalog-${id}`));

// Enforced from server-loaded store configuration, never from submitted flags.
function assertMerchLaunchPolicy({store, items, countryCode, paymentMethod}, HttpsError) {
  const scope = store?.launchScope;
  if (scope === undefined || scope === null || scope === "") return;
  // Keep the previously persisted scope readable during the closed-shop rollout,
  // but apply the narrowed allowlist to both versions (Tank is excluded).
  if (scope !== LAUNCH_SCOPE && scope !== "de-stripe-16-v1") {
    throw new HttpsError("failed-precondition", "Shop-Startkonfiguration ist ungueltig.");
  }
  if (`${countryCode || ""}`.trim().toUpperCase() !== "DE") {
    throw new HttpsError("failed-precondition", "Zum Start liefern wir ausschliesslich nach Deutschland.");
  }
  if (`${paymentMethod || ""}`.trim().toLowerCase() !== "stripe") {
    throw new HttpsError("failed-precondition", "Zum Start ist ausschliesslich Stripe freigegeben.");
  }
  if (!Array.isArray(items) || items.length === 0 ||
      items.some((item) => !ALLOWED_PRODUCTS.has(item.productId))) {
    throw new HttpsError("failed-precondition", "Mindestens ein Piece gehoert noch nicht zum freigegebenen Startsortiment.");
  }
  if (store.launchCostsReviewed !== true) {
    throw new HttpsError("failed-precondition", "Der Shopstart wartet noch auf die vollstaendige Kosten- und Versandfreigabe.");
  }
}

module.exports = {assertMerchLaunchPolicy};
