#!/usr/bin/env node
/**
 * One-off cleanup using `gcloud auth print-access-token` (no service-account JSON).
 * Removes obvious test / duplicate accounts from Auth + Firestore.
 *
 * Usage:
 *   node scripts/cleanup-orphan-users-gcloud.mjs --dry-run
 *   node scripts/cleanup-orphan-users-gcloud.mjs --apply
 */

import { execSync } from "node:child_process";

const PROJECT_ID = "skydown-a6add";

const KEEP_EMAILS = new Set([
  "nash.lioncorna@gmail.com",
  "skydownent@gmail.com",
  "review.apple.22kydwn@gmail.com",
  "maiif@hotmail.de",
  "mannkedarinka@yahoo.de",
  "paulfuyu@gmail.com",
  "thadudecontact@gmail.com",
  "dirkmannke@web.de",
  "georgios.sidiropoulos@hotmail.de",
  "itsblankbitch@gmail.com",
  "lunaticmoonshine@gmail.com",
  "oluwalolaje@gmail.com",
  "perezgarzons@gmail.com",
  "verderbenz.7pde@gmail.com",
]);

/** Canonical Auth UID per email (duplicates + orphan Firestore docs are removed). */
const KEEP_UID_BY_EMAIL = new Map([
  ["nash.lioncorna@gmail.com", "3Xj188XvQ4ZWT0LI9k1ccYAvGej1"],
  ["verderbenz.7pde@gmail.com", "BwAkKEaaBjNNYXfe4G094VeSUrr2"],
]);

/** Failed registration attempts (e.g. angiehorton.30235@gmail.com). */
const FAKE_GMAIL = /^[a-z0-9]+\.\d{4,6}@gmail\.com$/i;

function accessToken() {
  return execSync("gcloud auth print-access-token", { encoding: "utf8" }).trim();
}

function normalizeEmail(value) {
  return `${value || ""}`.trim().toLowerCase() || null;
}

function shouldDelete(email, uid, authUidForEmail) {
  if (!email) {
    return { delete: true, reason: "missing-email-orphan" };
  }

  if (email.endsWith("@example.com")) {
    return { delete: true, reason: "example-domain" };
  }
  if (FAKE_GMAIL.test(email)) {
    return { delete: true, reason: "fake-gmail-pattern" };
  }
  if (email.includes("qa.live.") || email.includes("uitest")) {
    return { delete: true, reason: "qa-pattern" };
  }

  if (KEEP_EMAILS.has(email)) {
    const keepUid = KEEP_UID_BY_EMAIL.get(email) || authUidForEmail;
    if (keepUid && uid !== keepUid) {
      return { delete: true, reason: "duplicate-or-orphan-profile" };
    }
    return { delete: false, reason: "protected" };
  }

  return { delete: true, reason: "unlisted-account" };
}

async function apiFetch(path, { method = "GET", body = null } = {}) {
  const token = accessToken();
  const response = await fetch(`https://${path}`, {
    method,
    headers: {
      Authorization: `Bearer ${token}`,
      "Content-Type": "application/json",
      "X-Goog-User-Project": PROJECT_ID,
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  const text = await response.text();
  let json = null;
  try {
    json = text ? JSON.parse(text) : null;
  } catch {
    json = { raw: text };
  }
  if (!response.ok) {
    throw new Error(`${method} ${path} -> ${response.status}: ${text.slice(0, 400)}`);
  }
  return json;
}

async function listAuthUsers() {
  const users = [];
  let pageToken = "";

  do {
    const query = new URLSearchParams({ pageSize: "1000" });
    if (pageToken) query.set("pageToken", pageToken);
    const data = await apiFetch(
        `identitytoolkit.googleapis.com/v1/projects/${PROJECT_ID}/accounts:query?${query}`,
        {
          method: "POST",
          body: { returnUserInfo: true },
        },
    );
    for (const account of data.userInfo || []) {
      users.push({
        uid: account.localId,
        email: normalizeEmail(account.email),
        createdAt: account.createdAt || "",
      });
    }
    pageToken = data.nextPageToken || "";
  } while (pageToken);

  return users;
}

async function listFirestoreUsers() {
  const docs = [];
  let pageToken = "";

  do {
    const query = new URLSearchParams({ pageSize: "100" });
    if (pageToken) query.set("pageToken", pageToken);
    const data = await apiFetch(
        `firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents/users?${query}`,
    );
    for (const doc of data.documents || []) {
      const uid = doc.name.split("/").pop();
      const fields = doc.fields || {};
      const email = normalizeEmail(fields.email?.stringValue);
      docs.push({ uid, email });
    }
    pageToken = data.nextPageToken || "";
  } while (pageToken);

  return docs;
}

async function deleteAuthUser(uid) {
  await apiFetch(
      `identitytoolkit.googleapis.com/v1/projects/${PROJECT_ID}/accounts:batchDelete`,
      {
        method: "POST",
        body: { localIds: [uid] },
      },
  );
}

async function deleteFirestoreDoc(collection, docId) {
  await apiFetch(
      `firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents/${collection}/${docId}`,
      { method: "DELETE" },
  ).catch((error) => {
    if (`${error.message}`.includes("404")) return;
    throw error;
  });
}

async function purgeUserData(uid) {
  const collections = [
    `users/${uid}`,
    `userProfiles/${uid}`,
    `uploadUsage/${uid}`,
    `galleryMeta/${uid}`,
  ];
  for (const path of collections) {
    await deleteFirestoreDoc(path.split("/")[0], path.split("/")[1]);
  }
}

async function main() {
  const apply = process.argv.includes("--apply");
  const dryRun = !apply;

  console.log(`Project: ${PROJECT_ID}`);
  console.log(`Mode: ${dryRun ? "DRY RUN" : "APPLY"}`);
  console.log(`Protected emails: ${Array.from(KEEP_EMAILS).join(", ")}`);
  console.log("");

  const [authUsers, firestoreUsers] = await Promise.all([
    listAuthUsers(),
    listFirestoreUsers(),
  ]);

  console.log(`Auth users: ${authUsers.length}`);
  console.log(`Firestore users docs: ${firestoreUsers.length}`);
  console.log("");

  const authByUid = new Map(authUsers.map((u) => [u.uid, u]));
  const authUidForEmail = new Map(
      authUsers.filter((u) => u.email).map((u) => [u.email, u.uid]),
  );
  const allUids = new Set([
    ...authUsers.map((u) => u.uid),
    ...firestoreUsers.map((u) => u.uid),
  ]);

  const toDelete = [];

  for (const uid of allUids) {
    const auth = authByUid.get(uid);
    const fs = firestoreUsers.find((d) => d.uid === uid);
    const email = auth?.email || fs?.email || null;
    const decision = shouldDelete(email, uid, authUidForEmail.get(email));
    if (decision.delete) {
      toDelete.push({ uid, email: email || "(no email)", reason: decision.reason, inAuth: Boolean(auth) });
    }
  }

  toDelete.sort((a, b) => (a.email || "").localeCompare(b.email || ""));

  console.log(`Will delete ${toDelete.length} account(s):`);
  toDelete.forEach((entry, index) => {
    console.log(
        `${index + 1}. ${entry.email} | uid=${entry.uid} | ${entry.reason}` +
        (entry.inAuth ? "" : " | firestore-only"),
    );
  });

  if (dryRun) {
    console.log("");
    console.log("Dry run only. Re-run with --apply to delete.");
    return;
  }

  if (toDelete.length === 0) {
    console.log("Nothing to delete.");
    return;
  }

  console.log("");
  for (const entry of toDelete) {
    await purgeUserData(entry.uid);
    if (entry.inAuth) {
      await deleteAuthUser(entry.uid);
    }
    console.log(`Deleted ${entry.email} (${entry.uid})`);
  }

  const remaining = await listFirestoreUsers();
  console.log("");
  console.log(`Done. Firestore users now: ${remaining.length}`);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
