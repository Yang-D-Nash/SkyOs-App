"use strict";

const crypto = require("node:crypto");
const {paidInvoiceDraft} = require("./paid-order-invoice");

function createPaidInvoiceRepository({firestore, bucket, timestamp, render, now = Date.now}) {
  async function prepare(orderId) {
    // Issue and number atomically. Retries always use the frozen invoice, never today's catalog.
    const invoiceRef = firestore.collection("paidOrderInvoices").doc(orderId);
    const invoice = await firestore.runTransaction(async (tx) => {
      const existing = await tx.get(invoiceRef);
      if (existing.exists) return existing.data();
      const order = (await tx.get(firestore.collection("orders").doc(orderId))).data();
      const settings = (await tx.get(firestore.collection("appConfig").doc("commerceSettings"))).data()?.invoice || {};
      const millis = now();
      const draft = paidInvoiceDraft(orderId, order || {}, settings, millis);
      const year = new Intl.DateTimeFormat("en", {year: "numeric", timeZone: "Europe/Berlin"}).format(new Date(millis));
      const counterRef = firestore.collection("paidOrderInvoiceCounters").doc(year);
      const previous = (await tx.get(counterRef)).data()?.lastNumber ?? 0;
      if (!Number.isSafeInteger(previous) || previous < 0 || previous >= 999999999) throw new Error("invoice_counter_invalid");
      const sequence = previous + 1;
      const number = `${settings.invoicePrefix}-A-${year}-${String(sequence).padStart(6, "0")}`;
      const record = {...draft, number, createdAt: timestamp()};
      tx.set(counterRef, {lastNumber: sequence, updatedAt: timestamp()});
      tx.create(invoiceRef, record);
      return record;
    });
    const receiptRef = firestore.collection("paidOrderInvoiceArchives").doc(orderId);
    const receipt = (await receiptRef.get()).data();
    const file = bucket.file(`private/order-invoices/${orderId}.pdf`);
    if (!receipt) {
      // A create-only Storage object survives a crash between upload and archive receipt.
      const [exists] = await file.exists();
      if (!exists) {
        const content = await render(invoice);
        if (content.length > 5 * 1024 * 1024) throw new Error("invoice_pdf_too_large");
        try {
          await file.save(content, {resumable: false, preconditionOpts: {ifGenerationMatch: 0},
            metadata: {contentType: "application/pdf", cacheControl: "private, no-store",
              metadata: {orderId, invoiceNumber: invoice.number}}});
        } catch (error) { if (Number(error.code) !== 412) throw error; }
      }
    }
    const [metadata] = await file.getMetadata();
    if (metadata.metadata?.orderId !== orderId || metadata.metadata?.invoiceNumber !== invoice.number ||
        Number(metadata.size) > 5 * 1024 * 1024) throw new Error("invoice_archive_invalid");
    const [content] = await file.download({validation: "crc32c"});
    const sha256 = crypto.createHash("sha256").update(content).digest("hex");
    if (receipt && (receipt.sha256 !== sha256 || receipt.generation !== metadata.generation)) {
      throw new Error("invoice_archive_changed");
    }
    if (!receipt) {
      await firestore.runTransaction(async (tx) => {
        const existing = await tx.get(receiptRef);
        if (existing.exists) {
          if (existing.data().sha256 !== sha256 || existing.data().generation !== metadata.generation) {
            throw new Error("invoice_archive_changed");
          }
          return;
        }
        tx.create(receiptRef, {number: invoice.number, path: file.name, generation: metadata.generation,
          sha256, byteLength: content.length, createdAt: timestamp()});
      });
    }
    return {invoice, attachment: {filename: `${invoice.number}.pdf`, content, contentType: "application/pdf"}};
  }
  return {prepare};
}

module.exports = {createPaidInvoiceRepository};
