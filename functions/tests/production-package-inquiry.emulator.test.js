"use strict";

const assert = require("node:assert/strict");
const {randomUUID, createHash} = require("node:crypto");
const fs = require("node:fs");
const path = require("node:path");
const test = require("node:test");
const vm = require("node:vm");
const admin = require("firebase-admin");
const {HttpsError} = require("firebase-functions/v2/https");
const {assertAppCheck} = require("../src/security/app-check");
const {DEFAULT_RUNTIME_CONFIG} = require("../src/security/constants");
const {normalizePackageInquiry, formatPackageNotification} = require("../src/requests/production-package-inquiry");
const {reserveProjectRequestAllowance} = require("../src/requests/project-request-limits");
const {createProjectNotificationJob, processProjectNotificationJobs, projectSmtpOptions} = require("../src/requests/project-notification-outbox");

const projectId = "demo-skydown-production-package";
let db, submit, schedule;
const env = {PROJECT_INQUIRIES_ENABLED: "true", PROJECT_INQUIRY_NOTIFICATIONS_ENABLED: "true"};
const runtime = {...DEFAULT_RUNTIME_CONFIG};
const sent = [];
const auth = {uid: randomUUID(), token: {email: `sample-${randomUUID()}@example.test`, email_verified: true}};
const sample = () => ({
  packageId: "mv-essentials", catalogVersion: "2026-12-19", clientRequestId: randomUUID(),
  fields: {project: "Test", deliverables: "Hook", date: "Flexibel", location: "Hamburg", participants: "2"},
});
const send = (payload) => submit({data: payload, auth, app: {appId: "fixture"}});
const snapshot = (id) => db.collection("appRequests").doc(id).get();
const job = (id) => db.collection("projectInquiryOutbox").doc(id).get();

test.before(() => {
  assert.equal(process.env.FIRESTORE_EMULATOR_HOST, "127.0.0.1:8187");
  admin.initializeApp({projectId});
  db = admin.firestore();
  const source = fs.readFileSync(path.resolve(__dirname, "../index.js"), "utf8");
  const entry = source.match(/^exports\.submitAppRequest = onCall\([\s\S]*?^\}\);/m)?.[0];
  const scheduler = source.match(/^exports\.processProjectInquiryNotifications = onSchedule\([\s\S]*?^\}\);/m)?.[0];
  const guard = source.match(/^async function assertCallableSecurity\([\s\S]*?^\}/m)?.[0];
  assert.ok(entry, "Production callable must be present");
  assert.ok(scheduler && guard, "Production scheduler and security guard must be present");
  const context = {
    exports: {}, onCall: (_, fn) => fn, onSchedule: (_, fn) => fn,
    smtpConnectionUrl: {value: () => "smtp://fake.invalid:587"}, HttpsError,
    // The Admin SDK checks Promise identity; adapt the isolated VM's Promise
    // to the host realm without replacing the real Firestore transaction.
    admin: {firestore: () => ({
      collection: db.collection.bind(db),
      runTransaction: (callback) => db.runTransaction(async (transaction) => callback(transaction)),
    })},
    assertAppCheck, getRuntimeConfig: async () => runtime,
    normalizeAppRequestPayload: (data, verifiedAuth) => normalizePackageInquiry(data, verifiedAuth),
    APP_REQUEST_KINDS: {project: "project_inquiry", productionPackage: "production_package_inquiry"},
    APP_REQUEST_STATUSES: {received: "received"},
    APP_REQUESTS_COLLECTION: "appRequests",
    process: {env},
    crypto: {createHash}, reserveProjectRequestAllowance, createProjectNotificationJob,
    processProjectNotificationJobs, projectSmtpOptions,
    DEFAULT_SUPPORT_EMAIL: "skydownent@gmail.com",
    formatAppRequestNotification: formatPackageNotification,
    logger: {info() {}, error() {}},
    nodemailer: {createTransport: () => ({
      sendMail: async (message) => { sent.push(message); return {accepted: [message.to], rejected: []}; },
    })},
    sendAppRequestNotification: () => assert.fail("Package path must not use a live transport"),
  };
  vm.runInNewContext([guard, entry, scheduler].join("\n"), context);
  submit = context.exports.submitAppRequest;
  schedule = context.exports.processProjectInquiryNotifications;
});

test.after(async () => { if (db) await db.terminate(); });

test("parallel repeats return one ID, server price and one archived job", async () => {
  const data = {...sample(), priceCents: 1};
  const receipts = await Promise.all([send(data), send(data), send(data)]);
  assert.equal(new Set(receipts.map((r) => r.requestId)).size, 1);
  const id = receipts[0].requestId;
  assert.equal((await snapshot(id)).data().packageSnapshot.priceCents, 99000);
  assert.equal((await job(id)).data().status, "queued");
  await assert.rejects(send({...data, fields: {...data.fields, location: "Berlin"}}), {code: "already-exists"});
  const messages = [];
  const worker = () => processProjectNotificationJobs({
    firestore: db, configured: true, allowed: async () => true,
    send: async (requestId, stored) => { messages.push(formatPackageNotification(requestId, stored)); return true; },
  });
  await Promise.all([worker(), worker()]);
  assert.equal(messages.length, 1);
  assert.match(messages[0].text, /990 € brutto/);
  assert.doesNotMatch(messages[0].text, /Tagessatz|Budget-Richtwert/);
  assert.equal((await snapshot(id)).data().notificationStatus, "sent");
  assert.equal((await send(data)).notificationStatus, "sent");
});

test("rejects stale catalog, unknown package, wrong fields and unverified email", async () => {
  const data = sample();
  await assert.rejects(send({...data, catalogVersion: "2026-12-02"}), {code: "failed-precondition"});
  await assert.rejects(send({...data, packageId: "foto-artist"}), {code: "failed-precondition"});
  await assert.rejects(send({...data, packageId: "creator-serie"}), {code: "failed-precondition"});
  await assert.rejects(send({...data, packageId: "unlisted"}), {code: "failed-precondition"});
  await assert.rejects(send({...data, fields: {...data.fields, upload: "not supported"}}), {code: "invalid-argument"});
  await assert.rejects(submit({
    data, auth: {uid: auth.uid, token: {...auth.token, email_verified: false}}, app: {appId: "fixture"},
  }), {code: "failed-precondition"});
  await assert.rejects(submit({data, auth}), {code: "failed-precondition"});
  await assert.rejects(submit({data, app: {appId: "fixture"}}), {code: "failed-precondition"});
});

test("runtime locks, feature switches and scheduler address are honored", async () => {
  const data = sample();
  const principal = {uid: randomUUID(), token: {...auth.token, email: `${randomUUID()}@example.test`}};
  const request = () => submit({data, auth: principal, app: {appId: "fixture"}});
  try {
    runtime.lockdown = true;
    await assert.rejects(request(), {code: "failed-precondition"});
    runtime.lockdown = false;
    env.PROJECT_INQUIRIES_ENABLED = "false";
    await assert.rejects(request(), {code: "failed-precondition"});
    env.PROJECT_INQUIRIES_ENABLED = "true";
    const receipt = await request();
    env.PROJECT_INQUIRY_NOTIFICATIONS_ENABLED = "false";
    await schedule();
    assert.equal((await job(receipt.requestId)).data().status, "queued");
    env.PROJECT_INQUIRY_NOTIFICATIONS_ENABLED = "true";
    await schedule();
    await schedule();
    const messages = sent.filter((mail) => mail.messageId.includes(receipt.requestId));
    assert.equal(messages.length, 1);
    assert.equal(messages[0].to, "skydownent@gmail.com");
    assert.equal(messages[0].replyTo, principal.token.email);
    assert.match(messages[0].subject, /SKYDOWN-Anfrage/);
    assert.equal((await snapshot(receipt.requestId)).data().notificationStatus, "sent");
  } finally {
    runtime.lockdown = false;
    env.PROJECT_INQUIRIES_ENABLED = "true";
    env.PROJECT_INQUIRY_NOTIFICATIONS_ENABLED = "true";
  }
});

test("remote validation and price-on-request snapshot", async () => {
  const base = sample();
  const fields = {project: "Test", deliverables: "Schnitt", date: "Flexibel", rawMinutes: "45", cameraCount: "1"};
  await assert.rejects(send({...base, packageId: "creator-edit", fields: {...fields, cameraCount: "0"}}),
    {code: "invalid-argument"});
  const remote = await send({...base, packageId: "creator-edit", fields});
  assert.equal((await snapshot(remote.requestId)).data().packageSnapshot.route, "Auf Distanz");
  const event = await send({...sample(), packageId: "event-individuell"});
  const stored = (await snapshot(event.requestId)).data();
  assert.equal(stored.packageSnapshot.priceCents, null);
  assert.match(formatPackageNotification(event.requestId, stored).text, /auf Anfrage/);
});

test("ambiguous mock transport is marked for review and never blindly resends", async () => {
  const calls = new Map();
  const worker = () => processProjectNotificationJobs({
    firestore: db, configured: true, allowed: async () => true,
    send: async (id) => {
      calls.set(id, (calls.get(id) || 0) + 1);
      throw new Error("Synthetic transport timeout");
    },
  });
  const {requestId} = await send(sample());
  await worker();
  await worker();
  assert.equal(calls.get(requestId), 1);
  assert.equal((await snapshot(requestId)).data().notificationStatus, "delivery_unknown");
});
