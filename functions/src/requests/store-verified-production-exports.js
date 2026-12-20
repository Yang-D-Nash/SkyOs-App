"use strict";

const {createAppleStoreBuildBinding} = require("../security/apple-store-build-binding");
const {createStoreBuildAdmission} = require("../security/store-build-admission");
const {createStoreBuildChallenges} = require("../security/store-build-challenges");
const {createAppleStoreTransactionVerifier, createPlayIntegrityDecoder} = require("../security/store-build-providers");
const {createStoreVerifiedProductionInquiry} = require("./store-verified-production-inquiry");

function createStoreVerifiedProductionExports({firestore, onCall, persistInquiry, env = process.env}) {
  if (env.PRODUCTION_STORE_PROOF_REQUIRED !== "true") return {};
  const ios = env.STORE_PROOF_IOS_FIREBASE_APP_ID;
  const android = env.STORE_PROOF_ANDROID_FIREBASE_APP_ID;
  if (!ios || !android || ios === android) throw new Error("Store proof Firebase app IDs are required.");
  const approvedReleases = JSON.parse(env.PRODUCTION_STORE_APPROVED_RELEASES || "{}");
  const challenges = createStoreBuildChallenges({
    firestore, platformByAppId: new Map([[ios, "ios"], [android, "android"]]),
  });
  const admit = createStoreBuildAdmission({
    verifyAppleTransaction: createAppleStoreTransactionVerifier(),
    verifyAppleBinding: createAppleStoreBuildBinding({firestore}),
    decodePlayIntegrity: createPlayIntegrityDecoder(),
    consumeChallenge: (context) => challenges.consume(context),
  });
  const flow = createStoreVerifiedProductionInquiry({
    challenges, admit, readApprovedReleases: async () => approvedReleases, persistInquiry,
  });
  const options = {region: "us-central1", enforceAppCheck: true, timeoutSeconds: 30, maxInstances: 2};
  return {
    issueProductionStoreChallenge: onCall(options, flow.issue),
    submitStoreVerifiedProductionInquiry: onCall(options, flow.submit),
  };
}

module.exports = {createStoreVerifiedProductionExports};
