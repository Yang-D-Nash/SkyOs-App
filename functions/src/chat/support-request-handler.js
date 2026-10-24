"use strict";
const policy = require("./direct-chat-policy");
const {createSupportConversation} = require("./support-conversation");

/** Separate support queue. Owner may assign requests, not read private user chats. */
function createSupportRequestHandler({firestore, HttpsError, assertOwner, loadSupportAccount,
  getRuntimeConfig, readAccountWriteLifecycle, recordAccountWriteLifecycle, now = Date.now}) {
  const fail = (code, text) => { throw new HttpsError(code, text); };
  const tickets = firestore.collection("supportRequests");
  const conversation = createSupportConversation({firestore, HttpsError,
    readAccountWriteLifecycle, recordAccountWriteLifecycle, now});
  const clean = value => ({id: value.id, title: value.data().title, body: value.data().body,
    status: value.data().status, liveRequested: value.data().liveRequested === true,
    createdAt: value.data().createdAt, revision: value.data().revision,
    assigned: Boolean(value.data().assignedTo)});
  return async request => {
    const uid = request.auth?.uid;
    if (!uid || request.auth.token?.firebase?.sign_in_provider === "anonymous") fail("unauthenticated", "Bitte anmelden.");
    if (!request.app) fail("failed-precondition", "App-Verifizierung fehlt.");
    const config = await getRuntimeConfig();
    if (config.supportRequestsEnabled !== true || config.lockdown === true || config.userWritesEnabled === false) {
      fail("unavailable", "In-App-Support ist noch nicht freigegeben. Bitte nutze den E-Mail-Kontakt.");
    }
    const data = request.data || {};
    const isOwner = request.auth.token?.role === "owner";
    const isStaff = isOwner || request.auth.token?.role === "admin";
    const owner = async () => {
      await assertOwner(request.auth);
      if (!isOwner) fail("permission-denied", "Bestätigte Ownerrolle erforderlich.");
    };
    if (!["create", "listMine", "queue", "assigned", "assign", "take", "close", "messages", "send"].includes(data.action)) fail("invalid-argument", "Unbekannte Supportaktion.");
    if (data.action === "queue" || data.action === "assign") await owner();
    if (data.action === "assigned" && !isStaff) fail("permission-denied", "Supportberechtigung erforderlich.");

    // Separate bounded request frequency. No unmetered automatic polling.
    await firestore.runTransaction(async tx => {
      const barrier = await readAccountWriteLifecycle(tx, firestore, uid);
      const ref = firestore.collection("supportRequestLimits").doc(uid);
      const row = await tx.get(ref);
      const old = row.data() || {}, day = Math.floor(now() / 86400000);
      const actions = (old.day === day ? old.actions : 0) + 1;
      if (!Number.isSafeInteger(actions) || actions < 1 || actions > 200) fail("resource-exhausted", "Supportlimit erreicht. Bitte nutze E-Mail.");
      recordAccountWriteLifecycle(tx, barrier);
      tx.set(ref, {...old, day, actions});
    });
    if (["listMine", "queue", "assigned"].includes(data.action)) {
      let query = tickets;
      if (data.action === "listMine") query = query.where("requester", "==", uid);
      if (data.action === "assigned") query = query.where("assignedTo", "==", uid);
      // First bounded window; no claim of a complete inbox or realtime availability.
      const rows = await query.orderBy("createdAt", "desc").limit(30).get();
      return {items: rows.docs.map(clean), windowLimited: rows.size === 30};
    }
    const id = policy.identifier(data.id, HttpsError);
    const ref = tickets.doc(data.action === "create" ? policy.pairID(uid, id) : id);
    if (data.action === "messages" || data.action === "send") return conversation({request, ref, isStaff});
    if (data.action === "create") {
      const title = policy.text(data.title, 120, HttpsError);
      const body = policy.text(data.body, 2000, HttpsError);
      return firestore.runTransaction(async tx => {
        const barrier = await readAccountWriteLifecycle(tx, firestore, uid);
        const existing = await tx.get(ref);
        const limitRef = firestore.collection("supportRequestLimits").doc(uid);
        const limits = await tx.get(limitRef);
        const globalRef = firestore.collection("supportRequestOperations").doc("capacity");
        const global = await tx.get(globalRef);
        if (existing.exists) {
          const old = existing.data();
          if (old.title !== title || old.body !== body || old.liveRequested !== (data.liveRequested === true)) fail("already-exists", "Anfragereferenz wurde bereits verwendet.");
          return {id: ref.id, status: old.status};
        }
        const day = Math.floor(now() / 86400000), old = limits.data() || {}, all = global.data() || {};
        const count = (old.createdDay === day ? old.created : 0) + 1;
        const total = (all.day === day ? all.created : 0) + 1;
        if (![count, total].every(value => Number.isSafeInteger(value) && value > 0) || count > 3 || total > 50) fail("resource-exhausted", "Heute sind keine weiteren In-App-Anfragen möglich. Bitte nutze E-Mail.");
        recordAccountWriteLifecycle(tx, barrier);
        tx.set(limitRef, {...old, createdDay: day, created: count});
        tx.set(globalRef, {day, created: total});
        tx.set(ref, {requester: uid, title, body, status: "requested", liveRequested: data.liveRequested === true,
          createdAt: now(), updatedAt: now(), revision: 0});
        return {id: ref.id, status: "requested"};
      });
    }
    let target = null;
    if (data.action === "assign") {
      const targetUid = policy.identifier(data.targetUid, HttpsError);
      target = await loadSupportAccount(targetUid);
      if (!target || target.disabled || !["owner", "admin"].includes(target.role)) fail("failed-precondition", "Zielkonto benötigt eine bestätigte Owner-/Adminrolle.");
      target.uid = targetUid;
    }
    return firestore.runTransaction(async tx => {
      const barrier = await readAccountWriteLifecycle(tx, firestore, uid);
      const row = await tx.get(ref);
      if (!row.exists) fail("not-found", "Supportanfrage nicht verfügbar.");
      const ticket = row.data();
      if (!isOwner && ticket.requester !== uid && !(isStaff && ticket.assignedTo === uid)) fail("permission-denied", "Keine Zuständigkeit für diese Anfrage.");
      if (ticket.revision !== data.revision) fail("aborted", "Anfrage wurde geändert. Bitte neu laden.");
      if (ticket.status === "closed") fail("failed-precondition", "Anfrage bereits geschlossen.");
      const updates = {revision: ticket.revision + 1, updatedAt: now()};
      let targetBarrier;
      if (data.action === "assign") {
        targetBarrier = await readAccountWriteLifecycle(tx, firestore, target.uid);
        updates.assignedTo = target.uid; updates.status = "assigned";
      } else if (data.action === "take") {
        if (!isStaff || ticket.assignedTo !== uid) fail("permission-denied", "Nur zugewiesener Support kann übernehmen.");
        updates.status = "in_progress";
      } else if (data.action === "close") { updates.status = "closed"; }
      recordAccountWriteLifecycle(tx, barrier);
      if (targetBarrier) recordAccountWriteLifecycle(tx, targetBarrier);
      tx.update(ref, updates);
      return {id: ref.id, status: updates.status};
    });
  };
}

module.exports = {createSupportRequestHandler};
