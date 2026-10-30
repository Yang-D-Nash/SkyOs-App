"use strict";
const {copy} = require("./policy");
function createNotificationAccess({firestore, accountEnabled}) {
  async function allowed(uid) {
    const [lifecycle, user] = await Promise.all([
      firestore.doc(`accountCommerceLifecycle/${uid}`).get(), accountEnabled(uid),
    ]);
    return user && (!lifecycle.exists || lifecycle.data().status === "active");
  }
  async function resolve(item) {
    if (!item || !copy[item.kind] || !await allowed(item.uid)) return null;
    if (item.category === "chats") {
      const chat = (await firestore.doc(`directChats/${item.reference}`).get()).data();
      if (!chat || !Array.isArray(chat.members) || chat.members.length !== 2 || !chat.members.includes(item.uid) || chat.status === "blocked") return null;
      const peer = chat.members.find(uid => uid !== item.uid);
      const [own, other] = await Promise.all([
        firestore.doc(`directChatAccounts/${item.uid}`).get(), firestore.doc(`directChatAccounts/${peer}`).get(),
      ]);
      if (!own.exists || !other.exists || own.data().disabled || other.data().disabled || !await allowed(peer)) return null;
      return {type: "chat", reference: item.reference, chat: {id: item.reference,
        peer: {name: other.data().name, handle: other.data().handle}, status: chat.status,
        incoming: chat.requestedBy !== item.uid, updatedAt: chat.updatedAt}};
    }
    if (item.category === "orders") {
      const order = (await firestore.doc(`orders/${item.reference}`).get()).data();
      if (!order || order.orderOwnerUid !== item.uid) return null;
      return {type: "order", reference: item.reference, status: order.fulfillmentStatus || order.paymentStatus || "unknown",
        payable: order.paymentStatus === "confirmed" && order.refunded !== true && !order.refundStatus && order.cancelled !== true &&
          !/refund|cancel|disput|chargeback/i.test(`${order.status || ""} ${order.stripeCheckoutStatus || ""}`)};
    }
    const ticket = (await firestore.doc(`supportRequests/${item.reference}`).get()).data();
    return ticket?.requester === item.uid ? {type: "support", reference: item.reference, status: ticket.status,
      support: {id: item.reference, title: ticket.title, body: ticket.body, status: ticket.status,
        revision: ticket.revision, createdAt: ticket.createdAt, liveRequested: ticket.liveRequested === true}} : null;
  }
  async function deliverable(item) {
    const target = await resolve(item);
    if (!target) return false;
    if (item.category !== "orders") return true;
    const stages = {order_preparing: "manual_preparing", order_ordered: "manual_ordered", order_shipped: "manual_shipped", order_tracking_updated: "manual_shipped", order_completed: "manual_completed"};
    if (stages[item.kind] && stages[item.kind] !== target.status) return false;
    if (item.kind === "order_paid" && ["manual_ordered", "manual_shipped", "manual_completed"].includes(target.status)) return false;
    return target.payable;
  }
  return {allowed, resolve, deliverable};
}
module.exports = {createNotificationAccess};
