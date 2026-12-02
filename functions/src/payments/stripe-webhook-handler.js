"use strict";
// HTTP transport only. Signature verification precedes parsing/dispatch; handlers own financial decisions.
function createStripeWebhookHandler({loadSecret, verifySignature, processCheckoutSubscription,
  processSubscriptionLifecycle, reconcileMerch, logger}) {
  return async (request, response) => {
    if (request.method !== "POST") return response.status(405).send("Method Not Allowed");
    const endpointSecret = loadSecret();
    if (!endpointSecret) return response.status(500).send("Webhook configuration unavailable");
    try {
      verifySignature({payloadBuffer: request.rawBody, signatureHeader: request.headers["stripe-signature"], endpointSecret});
    } catch {
      return response.status(400).send("Invalid signature");
    }
    let event;
    try {
      event = JSON.parse(request.rawBody.toString("utf8"));
      if (!event || typeof event.type !== "string" || !event.data?.object || typeof event.data.object !== "object") throw Error("invalid event");
    } catch {
      return response.status(400).send("Invalid event");
    }
    try {
      const checkout = await processCheckoutSubscription(event.type, event.data.object, event);
      if (checkout.handled) return response.status(200).json({received: true, aiSubscription: true, status: checkout.status || "ignored"});
      const lifecycle = await processSubscriptionLifecycle(event.type, event.data.object, event);
      if (lifecycle.handled) return response.status(200).json({received: true, aiSubscription: true, status: lifecycle.status || "ignored"});
      const result = await reconcileMerch(event);
      return response.status(result.statusCode).json(result.body);
    } catch {
      logger.error("Verified Stripe event needs retry; no automatic second purchase.", {eventType: event.type});
      return response.status(503).json({received: false, retry: true});
    }
  };
}
module.exports = {createStripeWebhookHandler};
