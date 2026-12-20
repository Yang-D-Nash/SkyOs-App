"use strict";

const {createHash} = require("node:crypto");
const {HttpsError} = require("firebase-functions/v2/https");
const {normalizePackageInquiry, KIND} = require("./production-package-inquiry");

function createStoreVerifiedProductionInquiry({challenges, admit, readApprovedReleases, persistInquiry}) {
  const denied = () => new HttpsError("permission-denied", "Für diese Anfrage fehlt die Store-Bestätigung.");
  const prepare = (request) => {
    if (!request.auth?.uid || !request.app?.appId) throw denied();
    const inquiry = normalizePackageInquiry(request.data?.inquiry ?? {}, request.auth);
    // Hash only normalized server-owned values; insertion order comes from the field schema.
    const fingerprint = createHash("sha256").update(JSON.stringify([
      inquiry.authUid, inquiry.contact.email, inquiry.clientRequestId,
      inquiry.packageSnapshot.id, inquiry.packageSnapshot.catalogVersion, inquiry.fields,
    ])).digest("hex");
    return {inquiry, operation: {scope: KIND, fingerprint}};
  };
  return {
    async issue(request) {
      const {operation} = prepare(request);
      const challenge = await challenges.issue(request, operation);
      if (!challenge) throw new HttpsError("resource-exhausted", "Bitte warte einen Moment.");
      return challenge;
    },
    async submit(request) {
      const {inquiry, operation} = prepare(request);
      const context = await challenges.read(request, request.data?.challengeId, operation);
      if (!context) throw denied();
      await admit({
        context, approvedReleases: await readApprovedReleases(),
        evidence: request.data?.evidence, appleBinding: request.data?.appleBinding,
      });
      // Do not return or mint transferable approval. Invoke the authorized action here.
      // On a transient persistence failure, request a new challenge for the same clientRequestId.
      return persistInquiry(inquiry, request);
    },
  };
}

module.exports = {createStoreVerifiedProductionInquiry};
