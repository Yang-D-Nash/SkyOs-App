"use strict";
const {createPrivateKey, sign} = require("node:crypto");
const fail = reason => {throw Object.assign(new Error(reason), {reason});};
const allowedFields = new Set(["schemaVersion", "enabled", "purpose", "environment", "bundleId", "appAppleId", "issuerId", "keyId", "privateKeyPEM"]);
function scopeValid(scope) {
  return scope && ["Production", "Sandbox"].includes(scope.environment) && typeof scope.bundleId === "string" &&
    /^[A-Za-z0-9][A-Za-z0-9.-]{0,199}$/.test(scope.bundleId) && Number.isSafeInteger(scope.appAppleId) && scope.appAppleId > 0;
}
function credentials(raw, scope) {
  if (typeof raw !== "string" || !raw || Buffer.byteLength(raw, "utf8") > 16384) fail("apple_status_auth_secret_invalid");
  let config;
  try {config = JSON.parse(raw);} catch {fail("apple_status_auth_secret_invalid");}
  if (!config || Array.isArray(config) || config.schemaVersion !== 1 || Object.keys(config).some(key => !allowedFields.has(key)))
    fail("apple_status_auth_config_invalid");
  if (config.enabled !== true) fail("apple_status_auth_disabled");
  if (config.purpose !== "app_store_server_api" || config.environment !== scope.environment ||
      config.bundleId !== scope.bundleId || config.appAppleId !== scope.appAppleId) fail("apple_status_auth_scope_mismatch");
  if (typeof config.keyId !== "string" || !/^[A-Z0-9]{10}$/.test(config.keyId) || typeof config.issuerId !== "string" ||
      !/^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$/i.test(config.issuerId)) fail("apple_status_auth_identifier_invalid");
  if (typeof config.privateKeyPEM !== "string" || config.privateKeyPEM.length > 8192 ||
      !/^-----BEGIN PRIVATE KEY-----\r?\n[A-Za-z0-9+/=\r\n]+\r?\n-----END PRIVATE KEY-----$/.test(config.privateKeyPEM.trim()))
    fail("apple_status_auth_key_invalid");
  let key;
  try {key = createPrivateKey({key: config.privateKeyPEM, format: "pem", type: "pkcs8"});}
  catch {fail("apple_status_auth_key_invalid");}
  if (key.type !== "private" || key.asymmetricKeyType !== "ec" || key.asymmetricKeyDetails?.namedCurve !== "prime256v1")
    fail("apple_status_auth_key_invalid");
  return {key, keyId: config.keyId, issuerId: config.issuerId, bundleId: config.bundleId};
}
// Fresh, scoped JWT per request. No credential/token memoization, file search, env fallback or provider IO.
function createAppleStatusTokenSupplier({readCredential, now = Date.now}) {
  return async scope => {
    if (!scopeValid(scope)) fail("apple_status_auth_scope_invalid");
    if (scope.signal?.aborted) fail("apple_status_auth_aborted");
    const millis = now();
    if (!Number.isSafeInteger(millis) || millis <= 0 || millis > 253402300799000) fail("apple_status_auth_clock_invalid");
    let raw;
    try {raw = await readCredential();} catch {fail("apple_status_auth_credentials_unavailable");}
    if (scope.signal?.aborted) fail("apple_status_auth_aborted");
    const config = credentials(raw, scope), iat = Math.floor(millis/1000);
    const encode = value => Buffer.from(JSON.stringify(value), "utf8").toString("base64url");
    const unsigned = `${encode({alg: "ES256", kid: config.keyId, typ: "JWT"})}.${encode({iss: config.issuerId,
      iat, exp: iat+300, aud: "appstoreconnect-v1", bid: config.bundleId})}`;
    let signature;
    try {signature = sign("sha256", Buffer.from(unsigned, "utf8"), {key: config.key, dsaEncoding: "ieee-p1363"});}
    catch {fail("apple_status_auth_signing_failed");}
    return `${unsigned}.${signature.toString("base64url")}`;
  };
}
module.exports = {createAppleStatusTokenSupplier};
