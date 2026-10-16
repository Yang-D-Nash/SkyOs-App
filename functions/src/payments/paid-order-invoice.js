"use strict";

const {customerOrderConfirmation} = require("./customer-order-confirmation");

function text(value, max = 200) {
  if (typeof value !== "string" || value.trim().length > max || /[\u0000-\u001f]/.test(value)) return "";
  return value.trim();
}

function invoiceConfigurationIssues(settings) {
  const issues = [];
  if (!text(settings.companyName)) issues.push("company_name_missing");
  if (!text(settings.companyAddress, 600)) issues.push("company_address_missing");
  if (!text(settings.taxNumber, 50) && !text(settings.vatId, 50)) issues.push("tax_identifier_missing");
  if (!/^[A-Za-z0-9-]{1,20}$/.test(settings.invoicePrefix || "")) issues.push("invoice_prefix_invalid");
  if (settings.taxRate !== 19) issues.push("unsupported_tax_rate");
  // Explicit operator review prevents accidentally issuing a second invoice series.
  if (settings.paidInvoiceAutomationReviewed !== true) issues.push("invoice_automation_review_missing");
  return issues;
}

/** Paid advance, DE/EUR/19% only. Never infer fulfillment or payment time from issue time. */
function paidInvoiceDraft(orderId, order, settings, issuedAtMillis) {
  customerOrderConfirmation(orderId, order, settings.supportEmail);
  const issues = invoiceConfigurationIssues(settings);
  if (issues.length) throw new Error("invoice_configuration_incomplete");
  if (order.fulfillmentProvider !== "manual" || order.shippingCountryCode !== "DE" || order.taxRate !== 19) {
    throw new Error("invoice_scope_unsupported");
  }
  const paymentMillis = order.paymentConfirmedAt?.toMillis?.();
  if (!Number.isFinite(paymentMillis) || paymentMillis > issuedAtMillis || !Number.isFinite(issuedAtMillis)) {
    throw new Error("payment_time_missing");
  }
  if (order.invoiceEmailConsent !== true) throw new Error("invoice_email_consent_missing");
  const address = order.shippingAddressData || {};
  const buyerName = text(order.customerName);
  if (!buyerName || !text(address.address1) || !text(address.zip, 30) || !text(address.city) || address.countryCode !== "DE") {
    throw new Error("invoice_recipient_incomplete");
  }
  const grossMinor = Math.round(order.totalAmount * 100);
  const netMinor = Math.round(grossMinor * 100 / 119);
  const taxMinor = grossMinor - netMinor;
  if (taxMinor !== Math.round(order.taxAmount * 100)) throw new Error("invoice_tax_mismatch");
  return {
    schemaVersion: 1, orderId, orderOwnerUid: text(order.orderOwnerUid, 128),
    kind: "paid_advance", currency: "EUR", taxRate: 19, issuedAtMillis, paymentMillis,
    seller: {name: text(settings.companyName), address: text(settings.companyAddress, 600),
      taxNumber: text(settings.taxNumber, 50), vatId: text(settings.vatId, 50)},
    buyer: {name: buyerName, address1: text(address.address1), address2: text(address.address2),
      zip: text(address.zip, 30), city: text(address.city), country: "Deutschland"},
    items: order.items.map((item) => ({name: text(item.name), size: text(item.size), color: text(item.color),
      quantity: item.quantity, unitGrossMinor: Math.round(item.unitPrice * 100)})),
    subtotalMinor: Math.round(order.subtotalAmount * 100), shippingMinor: Math.round(order.shippingAmount * 100),
    netMinor, taxMinor, grossMinor,
  };
}

module.exports = {paidInvoiceDraft, invoiceConfigurationIssues};
