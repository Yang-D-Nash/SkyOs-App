"use strict";
// Ephemeral keys exist in test-process memory only. Never write credentials or JWTs to artifacts.
const {generateKeyPairSync, verify} = require("node:crypto");
const {BUNDLE, APP_ID} = require("./apple-current-fixtures");
const pair = generateKeyPairSync("ec", {namedCurve: "prime256v1"});
function credential(change = {}) {return JSON.stringify({schemaVersion: 1, enabled: true, purpose: "app_store_server_api",
  environment: "Production", bundleId: BUNDLE, appAppleId: APP_ID, keyId: "LOCALKEY01",
  issuerId: "11111111-2222-4333-8444-555555555555", privateKeyPEM: pair.privateKey.export({format: "pem", type: "pkcs8"}), ...change});}
function inspect(token, key = pair.publicKey) {
  const parts = token.split(".");
  return {header: JSON.parse(Buffer.from(parts[0], "base64url")), claims: JSON.parse(Buffer.from(parts[1], "base64url")),
    valid: verify("sha256", Buffer.from(parts.slice(0, 2).join(".")), {key, dsaEncoding: "ieee-p1363"}, Buffer.from(parts[2], "base64url")),
    signatureBytes: Buffer.from(parts[2], "base64url").length};
}
module.exports = {credential, inspect};
