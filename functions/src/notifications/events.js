"use strict";
const p = require("./policy");
function createNotificationEvents({firestore, access, now = Date.now}) {
  async function enqueue(uid, kind, reference, revision, occurredAt = now()) {
    const runtime = (await firestore.doc("system/runtimeConfig").get()).data() || {};
    // A deploy must not create a notification archive or fan out historical events by accident.
    if (process.env.NOTIFICATIONS_V1_ENABLED !== "true" || runtime.notificationsV1?.enabled !== true || runtime.lockdown || runtime.userWritesEnabled === false) return;
    const item = p.event(uid, kind, reference, revision, Number.isSafeInteger(occurredAt) && occurredAt > 0 ? occurredAt : now());
    if (!await access.resolve(item)) return;
    const ref = firestore.doc(`notificationInbox/${uid}/items/${item.id}`), job = firestore.doc(`notificationDispatch/${item.id}`);
    await firestore.runTransaction(async tx => {
      const [existing, queued, barrier] = await Promise.all([tx.get(ref), tx.get(job), tx.get(firestore.doc(`accountCommerceLifecycle/${uid}`))]);
      if (barrier.exists && barrier.data().status !== "active") return;
      if (existing.exists || queued.exists) return;
      tx.create(ref, item);
      tx.create(job, {...item, status: "queued", expiresAt: now() + (item.category === "chats" ? 3600000 : 86400000)});
    });
  }
  return {
    async supportMessage(event) {
      const message = event.data?.data();
      const ticket = (await firestore.doc(`supportRequests/${event.params.requestId}`).get()).data();
      if (message && ticket && message.sender !== ticket.requester && p.validID(ticket.requester)) {
        await enqueue(ticket.requester, "support_reply", event.params.requestId, event.params.messageId, message.sentAt);
      }
    },
    async chatMessage(event) {
      const message = event.data?.data();
      if (!message || !p.validID(message.sender)) return;
      const chat = (await firestore.doc(`directChats/${event.params.chatId}`).get()).data();
      if (chat?.status !== "active" || !chat.members?.includes(message.sender)) return;
      for (const uid of chat.members.filter(uid => uid !== message.sender)) await enqueue(uid, "chat_message", event.params.chatId, event.params.messageId, message.sentAt);
    },
    async chatState(event) {
      const after = event.data?.after?.data(), before = event.data?.before?.data();
      if (!after || !Array.isArray(after.members) || after.members.length !== 2) return;
      if (!before && after.status === "pending") {
        for (const uid of after.members.filter(uid => uid !== after.requestedBy)) await enqueue(uid, "chat_request", event.params.chatId, "requested", after.updatedAt);
      } else if (before?.status === "pending" && after.status === "active") {
        await enqueue(after.requestedBy, "chat_accepted", event.params.chatId, "accepted", after.updatedAt);
      }
    },
    async order(event) {
      const after = event.data?.after?.data(), before = event.data?.before?.data();
      if (!after || !p.validID(after.orderOwnerUid)) return;
      const occurredAt = event.data?.after?.updateTime?.toMillis?.() || Date.parse(event.time);
      if (after.paymentStatus === "confirmed" && before?.paymentStatus !== "confirmed") await enqueue(after.orderOwnerUid, "order_paid", event.params.orderId, "confirmed", occurredAt);
      const stages = {manual_preparing: "order_preparing", manual_ordered: "order_ordered", manual_shipped: "order_shipped", manual_completed: "order_completed"};
      if (after.paymentStatus === "confirmed" && before?.fulfillmentStatus === "manual_shipped" &&
          after.fulfillmentStatus === "manual_shipped" && after.trackingNumber &&
          ["trackingNumber", "trackingURL", "shippingCarrier"].some(key => (before[key] || "") !== (after[key] || ""))) {
        await enqueue(after.orderOwnerUid, "order_tracking_updated", event.params.orderId, event.id, occurredAt);
      }
      if (after.paymentStatus === "confirmed" && before?.fulfillmentStatus !== after.fulfillmentStatus && stages[after.fulfillmentStatus]) {
        if (["manual_shipped", "manual_completed"].includes(after.fulfillmentStatus) && !after.trackingNumber) return;
        await enqueue(after.orderOwnerUid, stages[after.fulfillmentStatus], event.params.orderId, event.id, occurredAt);
      }
      // No guessed refund/cancel event: verified provider transitions need a separate adapter.
    },
  };
}
module.exports = {createNotificationEvents};
