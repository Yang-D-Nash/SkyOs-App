"use strict";

const {PDFDocument} = require("pdfkit");

/** No remote assets, HTML, JavaScript or public download URLs. A4, bounded customer text. */
function renderPaidInvoice(invoice, {preview = false} = {}) {
  return new Promise((resolve, reject) => {
    const date = (millis) => new Intl.DateTimeFormat("de-DE", {timeZone: "Europe/Berlin"}).format(new Date(millis));
    const money = (cents) => new Intl.NumberFormat("de-DE", {style: "currency", currency: "EUR"}).format(cents / 100);
    const doc = new PDFDocument({size: "A4", margin: 48, bufferPages: true,
      info: {Title: `${preview ? "MUSTER - " : ""}Vorauszahlungsrechnung ${invoice.number}`,
        Author: invoice.seller.name, CreationDate: new Date(invoice.issuedAtMillis)}});
    const chunks = [];
    doc.on("data", (chunk) => chunks.push(chunk));
    doc.on("error", reject);
    doc.on("end", () => resolve(Buffer.concat(chunks)));
    const width = doc.page.width - 96;
    const paragraph = (value, options = {}) => {
      doc.font("Helvetica").fontSize(10).fillColor("#222222").text(value, 48, doc.y, {width, lineGap: 3, ...options});
      doc.moveDown(0.55);
    };
    const ensureSpace = (height) => { if (doc.y + height > doc.page.height - 92) doc.addPage(); };
    if (preview) paragraph("MUSTER - KEINE GÜLTIGE RECHNUNG", {align: "right"});
    doc.font("Helvetica-Bold").fontSize(24).text("SKYDOWN", 48, doc.y, {width});
    doc.moveDown(0.6);
    paragraph(`${invoice.seller.name}\n${invoice.seller.address}`);
    paragraph([invoice.seller.taxNumber && `Steuernummer: ${invoice.seller.taxNumber}`,
      invoice.seller.vatId && `USt-ID: ${invoice.seller.vatId}`].filter(Boolean).join("\n"));
    doc.moveDown(0.5);
    doc.font("Helvetica-Bold").fontSize(17).text("Vorauszahlungsrechnung", {width});
    doc.moveDown(0.5);
    paragraph(`Rechnungsnummer: ${invoice.number}\nRechnungsdatum: ${date(invoice.issuedAtMillis)}\nBestellung: ${invoice.orderId}\nZahlungseingang bestätigt am: ${date(invoice.paymentMillis)}`);
    paragraph([invoice.buyer.name, invoice.buyer.address1, invoice.buyer.address2,
      `${invoice.buyer.zip} ${invoice.buyer.city}`, invoice.buyer.country].filter(Boolean).join("\n"));
    doc.moveDown(0.3);
    for (const [index, item] of invoice.items.entries()) {
      const description = `${index + 1}. ${item.name}\nFarbe: ${item.color || "-"} | Größe: ${item.size || "-"}\n${item.quantity} Stück × ${money(item.unitGrossMinor)} brutto = ${money(item.quantity * item.unitGrossMinor)}`;
      doc.font("Helvetica").fontSize(10);
      ensureSpace(doc.heightOfString(description, {width, lineGap: 3}) + 20);
      paragraph(description);
    }
    ensureSpace(170);
    doc.moveTo(48, doc.y).lineTo(doc.page.width - 48, doc.y).strokeColor("#CCCCCC").stroke();
    doc.moveDown(0.8);
    paragraph(`Artikel brutto: ${money(invoice.subtotalMinor)}\nVersand brutto: ${money(invoice.shippingMinor)}\nNettobetrag: ${money(invoice.netMinor)}\nUmsatzsteuer 19 %: ${money(invoice.taxMinor)}`);
    doc.font("Helvetica-Bold").fontSize(13).text(`Gesamtbetrag, bezahlt: ${money(invoice.grossMinor)}`, {width});
    doc.moveDown(0.8);
    ensureSpace(85);
    paragraph("Vollständig vereinnahmte Vorauszahlung für die oben bezeichneten Waren. Die Lieferung steht noch aus. Produktion nach bestätigter Zahlung; Lieferung innerhalb von bis zu sechs Wochen nach Zahlungseingang. Keine erneute Zahlung erforderlich.");
    const range = doc.bufferedPageRange();
    for (let i = range.start; i < range.start + range.count; i++) {
      doc.switchToPage(i);
      doc.font("Helvetica").fontSize(8).fillColor("#666666").text(`${invoice.number} | Seite ${i + 1} / ${range.count}`, 48, doc.page.height - 64, {width});
    }
    doc.end();
  });
}

module.exports = {renderPaidInvoice};
