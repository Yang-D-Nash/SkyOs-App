"use strict";

const policy = require("./direct-chat-policy");

/** Report excerpts only. This API never reads arbitrary directChats/messages. */
function createDirectChatModerationHandler({firestore, HttpsError, assertOwner,
  readAccountWriteLifecycle, recordAccountWriteLifecycle, now = Date.now}) {
  const fail = (code, message) => { throw new HttpsError(code, message); };
  const reports = firestore.collection("directChatReports");
  const summary = (doc) => {
    const data = doc.data();
    return {id: doc.id, reason: data.reason, status: data.status, createdAt: data.createdAt,
      revision: data.revision || 0, decision: data.decision || null, note: data.note || null};
  };

  return async (request) => {
    await assertOwner(request.auth);
    // Do not inherit the legacy owner-email fallback for private report access.
    if (request.auth?.token?.role !== "owner") fail("permission-denied", "Bestätigte Owner-Berechtigung erforderlich. Bitte Sitzung aktualisieren.");
    if (!request.app) fail("failed-precondition", "App-Verifizierung fehlt.");
    const uid = request.auth.uid;
    const data = request.data || {};
    if (data.action === "list" || data.action === "detail") {
      // Reads may continue during a chat pause, but not after owner account deletion begins.
      await firestore.runTransaction(async (tx) => {
        await readAccountWriteLifecycle(tx, firestore, uid);
      });
      if (data.action === "list") {
        const cursor = policy.pageCursor(data.cursor, HttpsError);
        let query = reports.orderBy("createdAt", "desc").orderBy("__name__", "desc").limit(26);
        if (cursor) query = query.startAfter(cursor.time, cursor.id);
        const rows = await query.get();
        const page = rows.docs.slice(0, 25);
        return {items: page.map(summary),
          cursor: rows.size > 25 ? `${page.at(-1).data().createdAt}_${page.at(-1).id}` : null};
      }
      const id = policy.identifier(data.reportID, HttpsError);
      const report = await reports.doc(id).get();
      if (!report.exists) fail("not-found", "Meldung nicht mehr verfügbar.");
      const record = report.data();
      return {...summary(report), excerpt: (record.excerpt || []).slice(0, 5).map((message) => ({
        text: message.text, sentAt: message.sentAt,
        speaker: message.sender === record.reported ? "reported" : "reporter",
      }))};
    }
    if (data.action !== "resolve") fail("invalid-argument", "Unbekannte Moderationsaktion.");
    const id = policy.identifier(data.reportID, HttpsError);
    const note = policy.text(data.note, 500, HttpsError);
    if (!["dismiss", "suspend"].includes(data.decision) ||
        !Number.isSafeInteger(data.revision) || data.revision < 0) {
      fail("invalid-argument", "Entscheidung oder Versionsstand fehlt.");
    }
    await firestore.runTransaction(async (tx) => {
      const ownBarrier = await readAccountWriteLifecycle(tx, firestore, uid);
      const ref = reports.doc(id);
      const report = await tx.get(ref);
      if (!report.exists) fail("not-found", "Meldung nicht mehr verfügbar.");
      const record = report.data();
      if ((record.revision || 0) !== data.revision || record.status !== "open") {
        fail("aborted", "Meldung wurde verändert. Bitte neu laden.");
      }
      let targetRef;
      let targetBarrier;
      if (data.decision === "suspend") {
        targetBarrier = await readAccountWriteLifecycle(tx, firestore, record.reported);
        targetRef = firestore.collection("directChatAccounts").doc(record.reported);
        const target = await tx.get(targetRef);
        if (!target.exists) fail("failed-precondition", "Chatkonto nicht mehr vorhanden. Meldung erneut prüfen.");
        if (record.reported === uid) fail("failed-precondition", "Eigene Sperre benötigt einen separaten Supportprozess.");
      }
      recordAccountWriteLifecycle(tx, ownBarrier);
      if (targetRef) {
        recordAccountWriteLifecycle(tx, targetBarrier);
        tx.update(targetRef, {disabled: true});
      }
      tx.update(ref, {status: "resolved", decision: data.decision, note,
        reviewedAt: now(), reviewedBy: uid, revision: data.revision + 1});
    });
    return {ok: true};
  };
}

module.exports = {createDirectChatModerationHandler};
