"use strict";

const {HttpsError} = require("firebase-functions/v2/https");

// Compose locally with a server-owned allowlist and real attestation adapters only.
function createStoreBuildHandlers({challenges, admit, readApprovedReleases}) {
  function requireContext(request) {
    if (!request.auth?.uid || !request.app?.appId) {
      throw new HttpsError("permission-denied", "Anmeldung und App-Bestätigung sind erforderlich.");
    }
  }
  return {
    async issue(request) {
      requireContext(request);
      const result = await challenges.issue(request);
      if (!result) throw new HttpsError("resource-exhausted", "Bitte warte kurz und versuche es erneut.");
      return result;
    },
    async redeem(request) {
      requireContext(request);
      const context = await challenges.read(request, request.data?.challengeId);
      if (!context) throw new HttpsError("permission-denied", "Die App-Bestätigung ist nicht mehr gültig.");
      return admit({
        context, approvedReleases: await readApprovedReleases(), evidence: request.data?.evidence,
        appleBinding: request.data?.appleBinding,
      });
    },
  };
}

module.exports = {createStoreBuildHandlers};
