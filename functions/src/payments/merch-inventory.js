"use strict";

// Build one update per product, aggregating duplicate cart lines before checking stock.
function planInventoryReservation(items, products) {
  const updates = new Map();
  const reservations = [];
  for (const item of items) {
    if (!Number.isInteger(item.quantity) || item.quantity < 1) throw new Error("Invalid quantity");
    const product = updates.get(item.productId) || structuredClone(products.get(item.productId));
    if (!product) throw new Error("Product missing");
    const variant = item.catalogVariantId ? product.variants?.find((entry) => entry.id === item.catalogVariantId) : null;
    if (item.catalogVariantId && !variant) throw new Error("Variant missing");
    const variantStock = variant?.stockQuantity != null;
    const tracked = variantStock || product.trackInventory === true;
    if (!tracked) continue;
    const target = variantStock ? variant : product;
    if (!Number.isInteger(target.stockQuantity) || target.stockQuantity < item.quantity) {
      throw new Error("Insufficient inventory");
    }
    target.stockQuantity -= item.quantity;
    updates.set(item.productId, product);
    reservations.push({productId: item.productId, variantId: variantStock ? item.catalogVariantId : null, quantity: item.quantity});
  }
  return {updates, reservations};
}

module.exports = {planInventoryReservation};
