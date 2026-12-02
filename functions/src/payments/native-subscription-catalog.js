"use strict";
// Receipt reconciliation is independent of the new-sales switch. Ambiguous plan ownership fails closed.
function nativeSubscriptionProductMap(settings, prefix) {
  if (!["ios", "android"].includes(prefix)) return {};
  const config = settings?.aiSubscriptions || {}, map = {};
  for (const [plan, name] of [["creator", "Creator"], ["studio", "Studio"]]) {
    for (const period of ["", "Yearly"]) {
      const raw = config[`${prefix}${name}${period}ProductId`];
      const id = typeof raw === "string" ? raw.trim() : "";
      if (!id) continue;
      if (map[id] && map[id] !== plan) return {};
      map[id] = plan;
    }
  }
  return map;
}
module.exports = {nativeSubscriptionProductMap};
