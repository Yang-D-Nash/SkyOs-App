"use strict";
const {createNotificationAPI} = require("./api");
const {createNotificationAccess} = require("./access");
const {createNotificationEvents} = require("./events");
const {createNotificationDispatch} = require("./dispatch");
function createNotificationExports({admin, onCall, onDocumentCreated, onDocumentWritten, HttpsError,
  readAccountWriteLifecycle, recordAccountWriteLifecycle}) {
  const firestore = admin.firestore();
  const access = createNotificationAccess({firestore, accountEnabled: async uid => {
    try { return !(await admin.auth().getUser(uid)).disabled; } catch (_) { return false; }
  }});
  const events = createNotificationEvents({firestore, access});
  const options = {region: "us-central1", minInstances: 0, maxInstances: 1, memory: "256MiB", timeoutSeconds: 60};
  const gated = handler => async event => {
    if (process.env.NOTIFICATIONS_V1_ENABLED === "true") return handler(event);
  };
  const api = {
    notificationsV1: onCall({...options, enforceAppCheck: true}, createNotificationAPI({firestore, HttpsError,
      readAccountWriteLifecycle, recordAccountWriteLifecycle, access})),
  };
  // Audit 04.12.: while the rollout flag is off, the triggers only woke up (often cold) on every chat message,
  // chat update, order write and support message to do nothing. Deploy them only when enabled.
  if (process.env.NOTIFICATIONS_V1_ENABLED !== "true") return api;
  return {
    ...api,
    notificationChatMessage: onDocumentCreated({...options, document: "directChats/{chatId}/messages/{messageId}", retry: false}, gated(events.chatMessage)),
    notificationChatState: onDocumentWritten({...options, document: "directChats/{chatId}", retry: false}, gated(events.chatState)),
    notificationOrderState: onDocumentWritten({...options, document: "orders/{orderId}", retry: false}, gated(events.order)),
    notificationSupportMessage: onDocumentCreated({...options, document: "supportRequests/{requestId}/messages/{messageId}", retry: false}, gated(events.supportMessage)),
    notificationDispatch: onDocumentCreated({...options, document: "notificationDispatch/{eventId}", retry: false},
      gated(createNotificationDispatch({firestore, messaging: admin.messaging(), access}))),
  };
}
module.exports = {createNotificationExports};
