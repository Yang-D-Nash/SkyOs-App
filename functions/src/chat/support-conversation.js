"use strict";
const policy = require("./direct-chat-policy");

/** Ticket-scoped text channel, not a private-chat backdoor or presence service. */
function createSupportConversation({firestore, HttpsError, readAccountWriteLifecycle,
  recordAccountWriteLifecycle, now = Date.now}) {
  return async ({request, ref, isStaff}) => {
    const uid = request.auth.uid, data = request.data;
    const sending = data.action === "send";
    const messageID = sending ? policy.identifier(data.messageID, HttpsError) : null;
    const text = sending ? policy.text(data.text, 2000, HttpsError) : null;
    if (!sending && data.cursor != null && (!Number.isSafeInteger(data.cursor) || data.cursor < 1)) {
      throw new HttpsError("invalid-argument", "Ungültiger Nachrichtencursor.");
    }
    return firestore.runTransaction(async tx => {
      const actorBarrier = await readAccountWriteLifecycle(tx, firestore, uid);
      const row = await tx.get(ref);
      const ticket = row.data();
      if (!ticket || (ticket.requester !== uid && !(isStaff && ticket.assignedTo === uid))) {
        throw new HttpsError("permission-denied", "Diese Supportunterhaltung ist nicht für dich freigegeben.");
      }
      if (!sending) {
        if (!["in_progress", "closed"].includes(ticket.status)) return {items: [], cursor: null, status: ticket.status, canSend: false};
        let query = ref.collection("messages").orderBy("sequence", "desc").limit(41);
        if (data.cursor != null) query = query.startAfter(data.cursor);
        const messages = await tx.get(query);
        const page = messages.docs.slice(0, 40);
        return {items: page.map(doc => ({id: doc.id, text: doc.data().text,
          own: doc.data().sender === uid, sentAt: doc.data().sentAt})),
        cursor: messages.size > 40 ? page.at(-1).data().sequence : null,
        status: ticket.status, canSend: ticket.status === "in_progress"};
      }
      if (ticket.status !== "in_progress") throw new HttpsError("failed-precondition", "Nachrichten sind erst nach Übernahme möglich.");
      const requesterBarrier = await readAccountWriteLifecycle(tx, firestore, ticket.requester);
      if (!ticket.assignedTo) throw new HttpsError("failed-precondition", "Keine Supportperson zugewiesen.");
      const staffBarrier = await readAccountWriteLifecycle(tx, firestore, ticket.assignedTo);
      const messageRef = ref.collection("messages").doc(`${uid}_${messageID}`);
      const existing = await tx.get(messageRef);
      if (existing.exists) {
        if (existing.data().text !== text) throw new HttpsError("already-exists", "Nachrichtenreferenz bereits verwendet.");
        return {ok: true};
      }
      const limitRef = firestore.collection("supportRequestLimits").doc(uid);
      const globalRef = firestore.collection("supportRequestOperations").doc("messageCapacity");
      const limit = await tx.get(limitRef), global = await tx.get(globalRef);
      const day = Math.floor(now() / 86400000), old = limit.data() || {}, all = global.data() || {};
      const count = (old.sentDay === day ? old.sentCount : 0) + 1;
      const total = (all.day === day ? all.sentCount : 0) + 1;
      if (![count, total].every(value => Number.isSafeInteger(value) && value > 0) || count > 50 || total > 500) {
        throw new HttpsError("resource-exhausted", "Support-Nachrichtenlimit erreicht. Bitte nutze den E-Mail-Kontakt.");
      }
      const sequence = (ticket.sequence ?? 0) + 1;
      if (!Number.isSafeInteger(sequence) || sequence < 1) throw new HttpsError("failed-precondition", "Nachrichtenstand muss geprüft werden.");
      if (now() - (ticket.lastSentAt?.[uid] || 0) < 1000) throw new HttpsError("resource-exhausted", "Bitte einen Moment warten.");
      recordAccountWriteLifecycle(tx, actorBarrier);
      recordAccountWriteLifecycle(tx, requesterBarrier);
      recordAccountWriteLifecycle(tx, staffBarrier);
      tx.set(limitRef, {...old, sentDay: day, sentCount: count});
      tx.set(globalRef, {day, sentCount: total});
      tx.set(messageRef, {text, sender: uid, sentAt: now(), sequence});
      tx.update(ref, {sequence, updatedAt: now(), lastSentAt: {...ticket.lastSentAt, [uid]: now()}});
      return {ok: true};
    });
  };
}

module.exports = {createSupportConversation};
