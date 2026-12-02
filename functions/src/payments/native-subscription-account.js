"use strict";
const crypto = require("node:crypto");

// Only consume the verified Play Developer API response, never client-supplied account claims.
function assertGoogleSubscriptionAccount({uid, purchase, errorFactory}) {
  if (typeof uid !== "string" || !uid.length) throw errorFactory("unauthenticated", "Anmeldung erforderlich.");
  const bound = purchase?.externalAccountIdentifiers?.obfuscatedExternalAccountId;
  if (typeof bound !== "string" || !/^[0-9a-f]{64}$/.test(bound)) {
    throw errorFactory("failed-precondition", "Für diesen älteren Play-Store-Kauf fehlt eine sichere Kontozuordnung. Bitte Support zur Zuordnungsprüfung kontaktieren; nicht erneut kaufen.");
  }
  const expected = crypto.createHash("sha256").update(uid, "utf8").digest("hex");
  if (!crypto.timingSafeEqual(Buffer.from(bound, "hex"), Buffer.from(expected, "hex"))) {
    throw errorFactory("permission-denied", "Dieser Play-Store-Kauf gehört nicht zu diesem App-Konto. Bitte mit dem ursprünglichen Konto anmelden.");
  }
}
module.exports = {assertGoogleSubscriptionAccount};
