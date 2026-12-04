"use strict";

const policy = require("./direct-chat-policy");
const {sanitizeChatCostPolicy, reserveChatDay} = require("./direct-chat-cost-policy");

/** Text-only cloud chat. Not end-to-end encrypted. All documents remain client-denied.
 * Deployment alone does not enable it: moderation and deletion rollout gates default off.
 */
function createDirectChatHandler({firestore, HttpsError, getRuntimeConfig,
  readAccountWriteLifecycle, recordAccountWriteLifecycle, now = Date.now}) {
  const fail = (code, message) => { throw new HttpsError(code, message); };
  const accountRef = (uid) => firestore.collection("directChatAccounts").doc(uid);
  const inbox = (uid) => firestore.collection("directChatInboxes").doc(uid).collection("items");
  const chatRef = (id) => firestore.collection("directChats").doc(id);
  const publicAccount = (data) => ({handle: data.handle, name: data.name});

  return async (request) => {
    const uid = request.auth?.uid;
    if (!uid || request.auth.token?.firebase?.sign_in_provider === "anonymous") {
      fail("unauthenticated", "Bitte mit deinem Konto anmelden.");
    }
    // Mandatory even if the app-wide App Check policy is temporarily permissive.
    if (!request.app) fail("failed-precondition", "App-Verifizierung fehlt.");
    const config = await getRuntimeConfig();
    if (config.directChatEnabled !== true || config.directChatModerationReady !== true ||
        config.directChatDeletionReady !== true || config.lockdown === true || config.userWritesEnabled === false) {
      fail("unavailable", "Chats sind noch nicht freigeschaltet.");
    }
    const data = request.data || {};
    const action = data.action;
    const allowed = ["profile", "setup", "inbox", "request", "messages", "send", "accept", "block", "report"];
    if (!allowed.includes(action)) fail("invalid-argument", "Unbekannte Chat-Aktion.");
    const costPolicy = sanitizeChatCostPolicy(config.directChatCostPolicy);
    if (Object.values(costPolicy).some((value) => value === null)) {
      fail("unavailable", "Chat ist noch nicht für den begrenzten Betrieb eingerichtet.");
    }
    const safetyAction = action === "block" || action === "report";
    // Opening Chats reads one own document: per-user metering stays, but it skips the shared daily
    // ledger. Every user writing one global document on each open serialized and retried (Audit 04.12.).
    const sharedLedger = action !== "profile";
    let ownProfile = null;

    // Bound read calls too: no unmetered directory scanning or inbox polling.
    await firestore.runTransaction(async (tx) => {
      const ref = firestore.collection("directChatLimits").doc(uid);
      // Shared admission ledger. Denied requests still have infrastructure costs.
      const globalRef = firestore.collection("directChatOperations").doc("dailyCapacity");
      // Independent reads share the same transaction/snapshot. Avoid three sequential
      // network waits on every profile, inbox and message request; all checks still
      // complete before any writes or response data are released.
      const [barrier, snapshot, scopedSnapshot] = await Promise.all([
        readAccountWriteLifecycle(tx, firestore, uid),
        tx.get(ref),
        sharedLedger ? tx.get(globalRef) : tx.get(accountRef(uid)),
      ]);
      const previous = snapshot.data() || {};
      const timestamp = now();
      const minute = Math.floor(timestamp / 60000);
      const day = Math.floor(timestamp / 86400000);
      const safetyMinuteCount = (previous.minute === minute ? previous.safetyMinuteCount ?? 0 : 0) + (safetyAction ? 1 : 0);
      const safetyDayCount = (previous.day === day ? previous.safetyDayCount ?? 0 : 0) + (safetyAction ? 1 : 0);
      const counters = [previous.minute === minute ? previous.minuteCount : 0,
        previous.day === day ? previous.dayCount : 0,
        previous.day === day ? previous.requestCount ?? 0 : 0,
        previous.day === day ? previous.sendAttempts ?? 0 : 0, safetyMinuteCount, safetyDayCount];
      if (counters.some((value) => !Number.isSafeInteger(value) || value < 0)) {
        fail("unavailable", "Chatkontingent muss geprüft werden.");
      }
      const minuteCount = previous.minute === minute ? previous.minuteCount + 1 : 1;
      const dayCount = previous.day === day ? previous.dayCount + 1 : 1;
      const requestCount = (previous.day === day ? previous.requestCount || 0 : 0) + (action === "request" ? 1 : 0);
      const sendAttempts = (previous.day === day ? previous.sendAttempts || 0 : 0) + (action === "send" ? 1 : 0);
      if (requestCount > 10) fail("resource-exhausted", "Heute sind keine weiteren Kontaktanfragen möglich.");
      if (safetyAction) {
        if (safetyMinuteCount > 10 || safetyDayCount > 20) {
          fail("resource-exhausted", "Zu viele Sicherheitsaktionen. Bitte kontaktiere den Support.");
        }
        recordAccountWriteLifecycle(tx, barrier);
        tx.set(ref, {...previous, minute, day,
          minuteCount: previous.minute === minute ? previous.minuteCount ?? 0 : 0,
          dayCount: previous.day === day ? previous.dayCount ?? 0 : 0,
          requestCount: previous.day === day ? previous.requestCount ?? 0 : 0,
          sendAttempts: previous.day === day ? previous.sendAttempts ?? 0 : 0,
          safetyMinuteCount, safetyDayCount});
        return;
      }
      if (minuteCount > 120 || dayCount > costPolicy.perUserDailyActions ||
          sendAttempts > costPolicy.perUserDailySendAttempts) fail("resource-exhausted", "Dein heutiges Chatlimit wurde erreicht. Bitte später erneut versuchen.");
      const reservation = sharedLedger ? reserveChatDay(costPolicy, scopedSnapshot.data(), day, action) : null;
      if (reservation && !reservation.allowed) fail("resource-exhausted", "Die heutige Chatkapazität ist erreicht. Bitte später erneut versuchen.");
      recordAccountWriteLifecycle(tx, barrier);
      tx.set(ref, {minute, day, minuteCount, dayCount, requestCount, sendAttempts, safetyMinuteCount, safetyDayCount});
      if (reservation) tx.set(globalRef, reservation.ledger);
      else ownProfile = scopedSnapshot;
    });

    if (action === "profile") {
      // Read inside the metering transaction: no second sequential round trip.
      const own = ownProfile;
      return {profile: own.exists ? {...publicAccount(own.data()), disabled: own.data().disabled === true} : null};
    }
    if (action === "setup") {
      const handle = policy.handle(data.handle, HttpsError);
      const name = policy.text(data.name, 40, HttpsError);
      await firestore.runTransaction(async (tx) => {
        const aliasRef = firestore.collection("directChatHandles").doc(handle);
        const [barrier, own, alias] = await Promise.all([
          readAccountWriteLifecycle(tx, firestore, uid),
          tx.get(accountRef(uid)),
          tx.get(aliasRef),
        ]);
        if (own.data()?.disabled === true) fail("permission-denied", "Dein Chatkonto ist gesperrt. Bitte kontaktiere den Support.");
        if (own.exists && own.data().handle !== handle) fail("failed-precondition", "Der Chatname kann hier nicht geändert werden.");
        if (alias.exists && alias.data().uid !== uid) fail("already-exists", "Dieser Chatname ist bereits vergeben.");
        recordAccountWriteLifecycle(tx, barrier);
        tx.set(accountRef(uid), {handle, name}, {merge: true});
        tx.set(aliasRef, {uid});
      });
      return {profile: {handle, name}};
    }
    if (action === "inbox") {
      const cursor = policy.pageCursor(data.cursor, HttpsError);
      let query = inbox(uid).orderBy("updatedAt", "desc").orderBy("__name__", "desc").limit(31);
      if (cursor) query = query.startAfter(cursor.time, cursor.id);
      const rows = await query.get();
      const page = rows.docs.slice(0, 30);
      return {items: page.map((doc) => ({id: doc.id, ...doc.data()})),
        cursor: rows.size > 30 ? `${page.at(-1).data().updatedAt}_${page.at(-1).id}` : null};
    }
    if (action === "request") {
      const handle = policy.handle(data.handle, HttpsError);
      const alias = await firestore.collection("directChatHandles").doc(handle).get();
      if (!alias.exists || alias.data().uid === uid) fail("not-found", "Chatkontakt nicht gefunden.");
      const peer = alias.data().uid;
      const id = policy.pairID(uid, peer);
      await firestore.runTransaction(async (tx) => {
        const [ownBarrier, peerBarrier, own, other, existing] = await Promise.all([
          readAccountWriteLifecycle(tx, firestore, uid),
          readAccountWriteLifecycle(tx, firestore, peer),
          tx.get(accountRef(uid)),
          tx.get(accountRef(peer)),
          tx.get(chatRef(id)),
        ]);
        if (!own.exists || !other.exists) fail("failed-precondition", "Chatprofil fehlt.");
        if (own.data().disabled === true || other.data().disabled === true) fail("permission-denied", "Kontakt nicht verfügbar.");
        if (existing.exists) {
          if (existing.data().status === "blocked") fail("permission-denied", "Kontakt nicht verfügbar.");
          return;
        }
        recordAccountWriteLifecycle(tx, ownBarrier);
        recordAccountWriteLifecycle(tx, peerBarrier);
        const chat = {members: [uid, peer], requestedBy: uid, status: "pending", updatedAt: now(), sequence: 0};
        tx.set(chatRef(id), chat);
        tx.set(inbox(uid).doc(id), {peer: publicAccount(other.data()), status: "pending", incoming: false, updatedAt: chat.updatedAt});
        tx.set(inbox(peer).doc(id), {peer: publicAccount(own.data()), status: "pending", incoming: true, updatedAt: chat.updatedAt});
      });
      return {id};
    }

    const id = policy.identifier(data.chatID, HttpsError);
    if (action === "messages") {
      const chat = await chatRef(id).get();
      if (!chat.exists || !chat.data().members.includes(uid)) fail("permission-denied", "Chat nicht verfügbar.");
      if (chat.data().status !== "active") return {items: [], cursor: null};
      const cursor = data.cursor;
      if (cursor != null && (!Number.isSafeInteger(cursor) || cursor < 1)) fail("invalid-argument", "Ungültiger Nachrichten-Cursor.");
      let query = chatRef(id).collection("messages").orderBy("sequence", "desc").limit(41);
      if (cursor != null) query = query.startAfter(cursor);
      const rows = await query.get();
      const page = rows.docs.slice(0, 40);
      return {items: page.map((doc) => ({id: doc.id, text: doc.data().text,
        sentAt: doc.data().sentAt, own: doc.data().sender === uid})),
        cursor: rows.size > 40 ? page.at(-1).data().sequence : null};
    }
    const messageID = action === "send" ? policy.identifier(data.messageID, HttpsError) : null;
    const body = action === "send" ? policy.text(data.text, 2000, HttpsError) : null;
    const reason = action === "report" ? policy.text(data.reason, 500, HttpsError) : null;
    await firestore.runTransaction(async (tx) => {
      const ownBarrier = await readAccountWriteLifecycle(tx, firestore, uid);
      const snapshot = await tx.get(chatRef(id));
      const chat = snapshot.data();
      if (!chat || !chat.members.includes(uid)) fail("permission-denied", "Chat nicht verfügbar.");
      const peer = chat.members.find((member) => member !== uid);
      const peerBarrier = await readAccountWriteLifecycle(tx, firestore, peer);
      if (action === "send" || action === "accept") {
        const ownAccount = await tx.get(accountRef(uid));
        const peerAccount = await tx.get(accountRef(peer));
        if (!ownAccount.exists || !peerAccount.exists || ownAccount.data().disabled === true || peerAccount.data().disabled === true) {
          fail("permission-denied", "Für diesen Kontakt sind Nachrichten gesperrt.");
        }
      }
      const timestamp = now();
      if (action === "send") {
        if (chat.status !== "active") fail("failed-precondition", "Die Anfrage muss zuerst angenommen werden.");
        const ref = chatRef(id).collection("messages").doc(`${uid}_${messageID}`);
        const existing = await tx.get(ref);
        if (existing.exists) {
          if (existing.data().text !== body) fail("already-exists", "Nachrichten-Referenz wurde bereits verwendet.");
          return; // Retried delivery cannot duplicate a message.
        }
        if (timestamp - (chat.lastSentAt?.[uid] || 0) < 1000) fail("resource-exhausted", "Bitte einen Moment warten.");
        const sequence = chat.sequence + 1;
        tx.set(ref, {text: body, sender: uid, sentAt: timestamp, sequence});
        tx.update(chatRef(id), {sequence, updatedAt: timestamp, lastSentAt: {...chat.lastSentAt, [uid]: timestamp}});
        for (const member of chat.members) tx.update(inbox(member).doc(id), {updatedAt: timestamp});
      } else if (action === "accept") {
        if (chat.status !== "pending" || chat.requestedBy === uid) fail("failed-precondition", "Keine eingehende Anfrage.");
        tx.update(chatRef(id), {status: "active", updatedAt: timestamp});
        for (const member of chat.members) tx.update(inbox(member).doc(id), {status: "active", updatedAt: timestamp});
      } else if (action === "block" || action === "report") {
        if (action === "report") {
          // Explicit report sends only a bounded excerpt into the private moderation queue.
          const recent = await tx.get(chatRef(id).collection("messages").orderBy("sequence", "desc").limit(5));
          const reportID = policy.pairID(uid, id);
          const reportRef = firestore.collection("directChatReports").doc(reportID);
          const previous = await tx.get(reportRef);
          if (previous.exists) fail("already-exists", "Du hast diesen Chat bereits gemeldet.");
          tx.set(reportRef, {
            reporter: uid, reported: peer, chatID: id, reason, status: "open", createdAt: timestamp,
            revision: 0,
            excerpt: recent.docs.map((doc) => ({id: doc.id, ...doc.data()})),
          });
        }
        tx.update(chatRef(id), {status: "blocked", updatedAt: timestamp});
        for (const member of chat.members) tx.update(inbox(member).doc(id), {status: "blocked", updatedAt: timestamp});
      }
      recordAccountWriteLifecycle(tx, ownBarrier);
      recordAccountWriteLifecycle(tx, peerBarrier);
    });
    return {ok: true};
  };
}

module.exports = {createDirectChatHandler};
