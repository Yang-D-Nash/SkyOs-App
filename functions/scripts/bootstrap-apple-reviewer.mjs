#!/usr/bin/env node
/**
 * Creates (or repairs) an Apple App Review test account in Firebase Auth + Firestore.
 *
 * Usage:
 *   export ACCESS_TOKEN="$(gcloud auth print-access-token)"
 *   node scripts/bootstrap-apple-reviewer.mjs
 */

const PROJECT = "skydown-a6add";
const REVIEW_EMAIL = process.env.REVIEW_EMAIL || "review.apple.22kydwn@gmail.com";
const REVIEW_PASSWORD = process.env.REVIEW_PASSWORD || "Review22kydwn2026!";
const REVIEW_USERNAME = process.env.REVIEW_USERNAME || "Apple Review";
const TOKEN = process.env.ACCESS_TOKEN || process.env.GCLOUD_ACCESS_TOKEN;

if (!TOKEN) {
  console.error("Set ACCESS_TOKEN via: export ACCESS_TOKEN=\"$(gcloud auth print-access-token)\"");
  process.exit(1);
}

const headers = {
  Authorization: `Bearer ${TOKEN}`,
  "Content-Type": "application/json",
  "X-Goog-User-Project": PROJECT,
};

async function createAuthUser() {
  const url = `https://identitytoolkit.googleapis.com/v1/projects/${PROJECT}/accounts`;
  const res = await fetch(url, {
    method: "POST",
    headers,
    body: JSON.stringify({
      email: REVIEW_EMAIL,
      password: REVIEW_PASSWORD,
      emailVerified: true,
      displayName: REVIEW_USERNAME,
      disabled: false,
    }),
  });
  const text = await res.text();
  if (!res.ok) {
    throw new Error(`Auth create ${res.status}: ${text}`);
  }
  return JSON.parse(text);
}

async function lookupUserByEmail() {
  const url = `https://identitytoolkit.googleapis.com/v1/projects/${PROJECT}/accounts:lookup`;
  const res = await fetch(url, {
    method: "POST",
    headers,
    body: JSON.stringify({email: [REVIEW_EMAIL]}),
  });
  const text = await res.text();
  if (!res.ok) {
    throw new Error(`Auth lookup ${res.status}: ${text}`);
  }
  return JSON.parse(text);
}

async function upsertUserDoc(uid) {
  const now = new Date().toISOString();
  const fields = {
    email: {stringValue: REVIEW_EMAIL},
    username: {stringValue: REVIEW_USERNAME},
    profileImageURL: {nullValue: null},
    profileImagePath: {nullValue: null},
    whatsApp: {nullValue: null},
    profileTagline: {nullValue: null},
    profileBio: {nullValue: null},
    instagramHandle: {nullValue: null},
    registrationDateEpochMillis: {integerValue: String(Date.now())},
    isAdmin: {booleanValue: false},
    role: {stringValue: "user"},
    quotaPlan: {stringValue: "free"},
    aiAccessEnabled: {booleanValue: false},
    termsAcceptedAt: {timestampValue: now},
    privacyAcceptedAt: {timestampValue: now},
    termsVersion: {stringValue: "2026-06-12"},
    privacyVersion: {stringValue: "2026-06-12"},
    legalConsentSource: {stringValue: "admin_bootstrap"},
    aiConsentGiven: {booleanValue: false},
    aiConsentUpdatedAt: {timestampValue: now},
    aiConsentSource: {stringValue: "awaiting_in_app_review_consent"},
    aiTextRequestsPerDay: {integerValue: "30"},
    aiVisualRequestsPerDay: {integerValue: "4"},
    aiAgentRequestsPerDay: {integerValue: "18"},
    aiHistoryRetentionDays: {integerValue: "3"},
    canManageMusicCatalog: {booleanValue: false},
    canManageVideoCatalog: {booleanValue: false},
    canModerateProfiles: {booleanValue: false},
  };

  const url =
    `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents/users/${uid}`;
  const res = await fetch(url, {
    method: "PATCH",
    headers,
    body: JSON.stringify({fields}),
  });
  const text = await res.text();
  if (!res.ok) {
    throw new Error(`Firestore upsert ${res.status}: ${text}`);
  }
}

async function ensureRuntimeConfigOpen() {
  const url =
    `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents/system/runtimeConfig`;
  const res = await fetch(url, {
    method: "PATCH",
    headers,
    body: JSON.stringify({
      fields: {
        lockdown: {booleanValue: false},
        registrationsEnabled: {booleanValue: true},
        userWritesEnabled: {booleanValue: true},
        uploadsEnabled: {booleanValue: true},
        appCheckAiSoftFailEnabled: {booleanValue: true},
        updatedBy: {stringValue: "bootstrap-apple-reviewer.mjs"},
      },
    }),
  });
  const text = await res.text();
  if (!res.ok) {
    throw new Error(`runtimeConfig patch ${res.status}: ${text}`);
  }
}

async function main() {
  await ensureRuntimeConfigOpen();
  console.log("runtimeConfig: registrations open");

  let uid;
  try {
    const created = await createAuthUser();
    uid = created.localId;
    console.log("auth: created", uid);
  } catch (error) {
    if (!String(error.message).includes("EMAIL_EXISTS")) {
      throw error;
    }
    const lookup = await lookupUserByEmail();
    uid = lookup.users?.[0]?.localId;
    if (!uid) {
      throw error;
    }
    console.log("auth: existing", uid);
  }

  await upsertUserDoc(uid);
  console.log("firestore: users/" + uid);

  console.log(
    JSON.stringify(
        {
          email: REVIEW_EMAIL,
          password: REVIEW_PASSWORD,
          username: REVIEW_USERNAME,
          uid,
        },
        null,
        2,
    ),
  );
}

main().catch((error) => {
  console.error("FAILED:", error.message);
  process.exit(1);
});
