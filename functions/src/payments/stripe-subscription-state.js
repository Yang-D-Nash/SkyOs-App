"use strict";
function stripeCheckoutSubscriptionStatus(type, session = {}) {
  if (["checkout.session.completed", "checkout.session.async_payment_succeeded"].includes(type))
    return session.payment_status === "paid" ? "active" : "checkout_pending";
  if (type === "checkout.session.async_payment_failed") return "past_due";
  if (type === "checkout.session.expired") return "expired";
  return "checkout_pending";
}
module.exports = {stripeCheckoutSubscriptionStatus};
