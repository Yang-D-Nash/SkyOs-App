#!/usr/bin/env node
/**
 * Lists and removes Firebase Auth test accounts plus related Firestore/Storage data.
 *
 * Protected by default: platform owner (nash.lioncorna@gmail.com) and support email.
 *
 * Usage:
 *   cd functions
 *   export GOOGLE_APPLICATION_CREDENTIALS="$HOME/Downloads/skydown-a6add-firebase-adminsdk-….json"
 *   node scripts/cleanup-test-accounts.mjs --project=skydown-a6add --dry-run
 *   node scripts/cleanup-test-accounts.mjs --project=skydown-a6add --apply
 *
 * Options:
 *   --dry-run              List matches only (default)
 *   --apply                Delete matched accounts
 *   --also-demo-data       Remove founder briefing seed docs (seed-founder-briefing-demo-data.mjs)
 *   --keep=email@x.com     Extra emails to never delete (comma-separated)
 *   --email=addr           Target one email (still respects --keep / owner)
 */

import { initializeApp, applicationDefault } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";
import { getStorage } from "firebase-admin/storage";
import { OWNER_EMAIL, DEFAULT_SUPPORT_EMAIL } from "../src/security/constants.js";

const AI_USAGE_EVENTS_COLLECTION = "aiUsageEvents";
const AI_MEMBERSHIP_EVENTS_COLLECTION = "aiMembershipEvents";

function parseArgs(argv) {
  const out = {
    projectId: process.env.GCLOUD_PROJECT || process.env.GOOGLE_CLOUD_PROJECT || null,
    dryRun: true,
    alsoDemoData: false,
    keepEmails: new Set([OWNER_EMAIL, DEFAULT_SUPPORT_EMAIL]),
    targetEmail: null,
  };

  for (const arg of argv.slice(2)) {
    if (arg === "--apply") out.dryRun = false;
    else if (arg === "--dry-run") out.dryRun = true;
    else if (arg === "--also-demo-data") out.alsoDemoData = true;
    else if (arg.startsWith("--project=")) out.projectId = arg.slice("--project=".length);
    else if (arg.startsWith("--keep=")) {
      arg.slice("--keep=".length)
          .split(",")
          .map((value) => normalizeEmail(value))
          .filter(Boolean)
          .forEach((email) => out.keepEmails.add(email));
    } else if (arg.startsWith("--email=")) {
      out.targetEmail = normalizeEmail(arg.slice("--email=".length));
    }
  }

  return out;
}

function normalizeEmail(value) {
  const trimmed = `${value || ""}`.trim().toLowerCase();
  return trimmed || null;
}

function isProtectedEmail(email, keepEmails) {
  return email && keepEmails.has(email);
}

function classifyTestAccount(userRecord) {
  const email = normalizeEmail(userRecord.email);
  const uid = `${userRecord.uid || ""}`.trim();
  const displayName = `${userRecord.displayName || ""}`.trim();

  if (!email && !uid) {
    return { isTest: false, reason: "no-email-or-uid" };
  }

  if (uid.startsWith("ui-test")) {
    return { isTest: true, reason: "uid:ui-test-prefix" };
  }

  if (email && email.endsWith("@skydown.app")) {
    return { isTest: true, reason: "email:@skydown.app" };
  }

  if (email && /^(creator|ui-test|test|demo|reviewer|sandbox)@/i.test(email)) {
    return { isTest: true, reason: "email:test-local-part" };
  }

  if (email && /(\+test|test\+|\.test@|@test\.|uitest|fixture|review)/i.test(email)) {
    return { isTest: true, reason: "email:test-pattern" };
  }

  if (/uitest|ui test|fixture|review session/i.test(displayName)) {
    return { isTest: true, reason: "displayName:test-pattern" };
  }

  return { isTest: false, reason: "regular-account" };
}

async function listAllAuthUsers(auth) {
  const users = [];
  let nextPageToken;

  do {
    const page = await auth.listUsers(1000, nextPageToken);
    users.push(...page.users);
    nextPageToken = page.pageToken;
  } while (nextPageToken);

  return users;
}

async function deleteDocumentReferences(firestore, references) {
  if (!references.length) return 0;

  const uniqueReferences = Array.from(
      new Map(references.filter(Boolean).map((ref) => [ref.path, ref])).values(),
  );

  let deletedCount = 0;
  for (let index = 0; index < uniqueReferences.length; index += 400) {
    const batch = firestore.batch();
    const chunk = uniqueReferences.slice(index, index + 400);
    for (const reference of chunk) {
      batch.delete(reference);
      deletedCount += 1;
    }
    await batch.commit();
  }

  return deletedCount;
}

async function deleteDocumentsFromSnapshot(firestore, snapshot) {
  return deleteDocumentReferences(firestore, snapshot.docs.map((doc) => doc.ref));
}

async function deleteOrdersForAccount(firestore, uid, email = null) {
  const orderReferences = [];
  const byUid = await firestore.collection("orders").where("orderOwnerUid", "==", uid).get();
  orderReferences.push(...byUid.docs.map((doc) => doc.ref));

  if (email) {
    const byEmail = await firestore.collection("orders").where("userEmail", "==", email).get();
    orderReferences.push(...byEmail.docs.map((doc) => doc.ref));
  }

  return deleteDocumentReferences(firestore, orderReferences);
}

async function deleteCollectionDocumentsByField(firestore, collectionName, fieldName, fieldValue) {
  const normalizedValue = `${fieldValue || ""}`.trim();
  if (!normalizedValue) return 0;

  const snapshot = await firestore
      .collection(collectionName)
      .where(fieldName, "==", normalizedValue)
      .get();

  return deleteDocumentsFromSnapshot(firestore, snapshot);
}

async function deleteStoragePrefix(storage, prefix) {
  const bucket = storage.bucket();
  const [files] = await bucket.getFiles({ prefix });
  await Promise.all(files.map((file) => file.delete()));
  return files.length;
}

async function purgeUserAccountData(firestore, storage, uid, email = null) {
  await firestore.recursiveDelete(firestore.doc(`users/${uid}`));
  await firestore.recursiveDelete(firestore.collection("galleryMeta").doc(uid).collection("items"));
  await firestore.doc(`galleryMeta/${uid}`).delete().catch(() => {});
  await firestore.doc(`userProfiles/${uid}`).delete().catch(() => {});
  await firestore.doc(`uploadUsage/${uid}`).delete().catch(() => {});
  await firestore.doc(`adminConfig/automationN8n_${uid}`).delete().catch(() => {});
  await firestore.doc(`adminConfig/agentProfile_${uid}`).delete().catch(() => {});

  const uploadSlotsSnapshot = await firestore
      .collection("uploadSlots")
      .where("ownerUid", "==", uid)
      .get();

  const [
    deletedOrders,
    deletedUploadSlots,
    deletedStorageObjects,
    deletedAiUsageEvents,
    deletedAiMembershipEvents,
  ] = await Promise.all([
    deleteOrdersForAccount(firestore, uid, email),
    deleteDocumentsFromSnapshot(firestore, uploadSlotsSnapshot),
    deleteStoragePrefix(storage, `users/${uid}/`),
    deleteCollectionDocumentsByField(firestore, AI_USAGE_EVENTS_COLLECTION, "uid", uid),
    deleteCollectionDocumentsByField(firestore, AI_MEMBERSHIP_EVENTS_COLLECTION, "uid", uid),
  ]);

  return {
    deletedOrders,
    deletedUploadSlots,
    deletedStorageObjects,
    deletedAiUsageEvents,
    deletedAiMembershipEvents,
  };
}

async function removeFounderDemoData(firestore, dryRun) {
  const collections = ["founder_daily_kpis", "founder_risks", "founder_highlights"];
  let removed = 0;

  for (const collectionName of collections) {
    const snapshot = await firestore.collection(collectionName).get();
    const seedDocs = snapshot.docs.filter((doc) => {
      const data = doc.data() || {};
      const id = doc.id;
      return data.source === "seed-founder-briefing-demo-data.mjs" || id.startsWith("seed-");
    });

    if (dryRun) {
      removed += seedDocs.length;
      continue;
    }

    for (let index = 0; index < seedDocs.length; index += 400) {
      const batch = firestore.batch();
      const chunk = seedDocs.slice(index, index + 400);
      chunk.forEach((doc) => batch.delete(doc.ref));
      await batch.commit();
      removed += chunk.length;
    }
  }

  return removed;
}

async function main() {
  const args = parseArgs(process.argv);
  if (!args.projectId) {
    console.error("Missing --project=skydown-a6add (or GCLOUD_PROJECT).");
    process.exit(1);
  }

  initializeApp({
    projectId: args.projectId,
    credential: applicationDefault(),
  });

  const auth = getAuth();
  const firestore = getFirestore();
  const storage = getStorage();

  const allUsers = await listAllAuthUsers(auth);
  const candidates = [];

  for (const userRecord of allUsers) {
    const email = normalizeEmail(userRecord.email);
    if (args.targetEmail && email !== args.targetEmail) {
      continue;
    }
    if (isProtectedEmail(email, args.keepEmails)) {
      continue;
    }

    const classification = classifyTestAccount(userRecord);
    if (args.targetEmail || classification.isTest) {
      candidates.push({
        uid: userRecord.uid,
        email: email || "(no email)",
        displayName: userRecord.displayName || "",
        reason: args.targetEmail ? "manual:--email" : classification.reason,
      });
    }
  }

  console.log(`Project: ${args.projectId}`);
  console.log(`Mode: ${args.dryRun ? "DRY RUN" : "APPLY"}`);
  console.log(`Protected: ${Array.from(args.keepEmails).join(", ")}`);
  console.log(`Auth users total: ${allUsers.length}`);
  console.log(`Matched test accounts: ${candidates.length}`);
  console.log("");

  if (candidates.length === 0) {
    console.log("No test accounts matched.");
  } else {
    candidates.forEach((entry, index) => {
      console.log(
          `${index + 1}. ${entry.email} | uid=${entry.uid} | ${entry.reason}` +
          (entry.displayName ? ` | name=${entry.displayName}` : ""),
      );
    });
  }

  if (args.alsoDemoData) {
    const demoCount = await removeFounderDemoData(firestore, args.dryRun);
    console.log("");
    console.log(
        `${args.dryRun ? "Would remove" : "Removed"} ${demoCount} founder demo document(s).`,
    );
  }

  if (args.dryRun) {
    console.log("");
    console.log("Dry run only. Re-run with --apply to delete.");
    return;
  }

  if (candidates.length === 0) {
    return;
  }

  console.log("");
  for (const entry of candidates) {
    const email = entry.email === "(no email)" ? null : entry.email;
    const summary = await purgeUserAccountData(firestore, storage, entry.uid, email);
    await auth.deleteUser(entry.uid);
    console.log(`Deleted ${entry.email} (${entry.uid})`, summary);
  }

  console.log("");
  console.log(`Done. Deleted ${candidates.length} account(s).`);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
