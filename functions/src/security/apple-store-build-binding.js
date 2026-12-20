"use strict";

const {createHash} = require("node:crypto");

const identity = {teamIdentifier: "F3BNLG6L7P", bundleIdentifier: "com.skydown.ios"};

function createAppleStoreBuildBinding({firestore, loadVerifier = () => import("node-app-attest")}) {
  const keys = firestore.collection("storeBuildAppleKeys");
  return async ({context, evidence, appleBinding}) => {
    const {keyId, assertion, attestation} = appleBinding;
    const verifier = await loadVerifier();
    const ref = keys.doc(createHash("sha256").update(keyId).digest("hex"));
    const enrollment = typeof attestation === "string" && attestation.length > 0;
    if (enrollment && attestation.length > 16_384) return false;
    const snapshot = await ref.get();
    const previous = snapshot.data();
    if (previous && (previous.uid !== context.uid || previous.appId !== context.appId)) return false;
    let publicKey = previous?.publicKey;
    if (!previous) {
      if (!enrollment) return false;
      const validated = await verifier.verifyAttestation({
        ...identity, keyId, allowDevelopmentEnvironment: false,
        attestation: Buffer.from(attestation, "base64"), challenge: context.requestHash,
      });
      if (validated.keyId !== keyId || validated.environment !== "production") return false;
      publicKey = validated.publicKey;
    }
    if (typeof publicKey !== "string" || !publicKey) return false;
    const signCount = previous?.signCount ?? 0;
    const result = await verifier.verifyAssertion({
      ...identity, assertion: Buffer.from(assertion, "base64"),
      payload: `skydown-store-build-v1\n${context.requestHash}\n${evidence}`,
      publicKey, signCount,
    });
    if (!Number.isSafeInteger(result.signCount) || result.signCount <= signCount) return false;
    return firestore.runTransaction(async (tx) => {
      const existing = (await tx.get(ref)).data();
      if (existing) {
        if (existing.uid !== context.uid || existing.appId !== context.appId ||
            existing.publicKey !== publicKey || existing.signCount >= result.signCount) return false;
        tx.update(ref, {signCount: result.signCount});
      } else {
        if (previous) return false;
        tx.create(ref, {uid: context.uid, appId: context.appId, publicKey, signCount: result.signCount});
      }
      return true;
    });
  };
}

module.exports = {createAppleStoreBuildBinding};
