"use strict";

const admin = require("firebase-admin");
const {HttpsError} = require("firebase-functions/v2/https");
const {OWNER_EMAIL, USER_QUOTA_PLANS, USER_ROLES} = require("./constants");
const {areRegistrationsBlocked} = require("./runtime-config");
const {assertAccountWritesAllowed, readAccountWriteLifecycle, recordAccountWriteLifecycle} = require("./account-commerce-lifecycle");
const {defaultAiLimitsForQuotaPlan, defaultQuotaPlanForRole, normalizeEmail, setUserRoleClaims} = require("./roles");

function nonEmptyString(value) {
  return typeof value === "string" && value.trim().length > 0 ? value.trim() : "";
}

function sanitizeUsername(username, email, displayName = "") {
  const candidate = nonEmptyString(username) ||
    nonEmptyString(displayName) ||
    nonEmptyString(email).split("@")[0] ||
    "Skydown User";
  return candidate.length <= 32 ? candidate : candidate.slice(0, 32).trim();
}

function parseRegistrationConsent(data = {}) {
  const consent = data && typeof data === "object" && !Array.isArray(data) ? data : {};
  const acceptedTerms = consent.acceptedTerms === true;
  const acceptedPrivacyPolicy = consent.acceptedPrivacyPolicy === true;
  const aiConsentEnabled = consent.aiConsentEnabled === true;
  const legalVersionLabel = nonEmptyString(consent.legalVersionLabel) || "unknown";
  const consentSource = nonEmptyString(consent.consentSource) || "server_bootstrap";

  if (!acceptedTerms || !acceptedPrivacyPolicy) {
    throw new HttpsError("invalid-argument", "AGB und Datenschutz muessen akzeptiert werden.");
  }

  return {
    acceptedTerms,
    acceptedPrivacyPolicy,
    aiConsentEnabled,
    legalVersionLabel,
    consentSource,
  };
}

async function bootstrapRegisteredUser(request) {
  const uid = nonEmptyString(request.auth?.uid);
  if (!uid) {
    throw new HttpsError("unauthenticated", "Bitte melde dich an.");
  }

  const email = normalizeEmail(request.auth?.token?.email);
  await assertAccountWritesAllowed(uid);
  if (!email) {
    throw new HttpsError("failed-precondition", "E-Mail im Auth-Token fehlt.");
  }

  const runtimeConfig = request.runtimeConfig;
  const role = email === OWNER_EMAIL ? USER_ROLES.owner : USER_ROLES.user;
  if (role !== USER_ROLES.owner && areRegistrationsBlocked(runtimeConfig, role)) {
    throw new HttpsError("failed-precondition", "Registrierungen sind derzeit pausiert.");
  }

  const username = sanitizeUsername(
      request.data?.username,
      email,
      nonEmptyString(request.auth?.token?.name),
  );
  const whatsApp = nonEmptyString(request.data?.whatsApp) || "";
  const consent = parseRegistrationConsent(request.data?.registrationConsent);
  const quotaPlan = defaultQuotaPlanForRole(role);
  const defaults = defaultAiLimitsForQuotaPlan(quotaPlan);
  const now = admin.firestore.FieldValue.serverTimestamp();
  const registrationDateEpochMillis = Date.now();

  const userDocRef = admin.firestore().doc(`users/${uid}`);
  const firestore = admin.firestore();
  const creation = await firestore.runTransaction(async (transaction) => {
  const barrier = await readAccountWriteLifecycle(transaction, firestore, uid);
  const existingSnapshot = await transaction.get(userDocRef);
  if (existingSnapshot.exists) {
    return {
      uid,
      email,
      username: nonEmptyString(existingSnapshot.data()?.username) || username,
      created: false,
      alreadyExists: true,
    };
  }

  transaction.set(userDocRef, {
    email,
    username,
    profileImageURL: null,
    profileImagePath: null,
    whatsApp: whatsApp || null,
    profileTagline: null,
    profileBio: null,
    instagramHandle: null,
    registrationDateEpochMillis,
    isAdmin: false,
    role: USER_ROLES.user,
    quotaPlan,
    aiAccessEnabled: consent.aiConsentEnabled,
    termsAcceptedAt: now,
    privacyAcceptedAt: now,
    termsVersion: consent.legalVersionLabel,
    privacyVersion: consent.legalVersionLabel,
    legalConsentSource: consent.consentSource,
    aiConsentGiven: consent.aiConsentEnabled,
    aiConsentUpdatedAt: now,
    aiConsentSource: consent.consentSource,
    aiTextRequestsPerDay: defaults.text,
    aiVisualRequestsPerDay: defaults.visual,
    aiAgentRequestsPerDay: defaults.agent,
    aiHistoryRetentionDays: defaults.historyRetentionDays,
    canManageMusicCatalog: false,
    canManageVideoCatalog: false,
    canModerateProfiles: false,
    registrationBootstrapSource: "bootstrapRegisteredUser",
    registrationBootstrappedAt: now,
  });

  transaction.set(firestore.doc(`userProfiles/${uid}`), {
    ownerUid: uid,
    username,
    profileImageURL: null,
    profileImagePath: null,
    profileTagline: null,
    profileBio: null,
    instagramHandle: null,
    whatsApp: whatsApp || null,
    createdAt: now,
    updatedAt: now,
  }, {merge: true});

  recordAccountWriteLifecycle(transaction, barrier);
  return {alreadyExists: false};
  });
  if (creation.alreadyExists) return creation;

  await assertAccountWritesAllowed(uid);
  await setUserRoleClaims({
    uid,
    requestedRole: role,
    updatedByUid: uid,
    updatedByEmail: email,
  });

  return {
    uid,
    email,
    username,
    role,
    created: true,
    alreadyExists: false,
  };
}

module.exports = {
  bootstrapRegisteredUser,
  parseRegistrationConsent,
  sanitizeUsername,
};
