"use strict";
const {createAppleStatusTokenSupplier} = require("./apple-status-auth");
const {createAppleStatusClient} = require("./apple-status-client");
// Composition only. The secret is loaded lazily during a bounded request, never at module initialization.
function createAuthenticatedAppleStatusReader({readCredential, fetchImpl = fetch, now = Date.now}) {
  return createAppleStatusClient({getToken: createAppleStatusTokenSupplier({readCredential, now}), fetchImpl});
}
module.exports = {createAuthenticatedAppleStatusReader};
