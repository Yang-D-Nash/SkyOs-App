"use strict";
// Bounded TSV reader, including quoted tabs/newlines and escaped double quotes.
function readReportTsv(text) {
  if (typeof text !== "string" || Buffer.byteLength(text, "utf8") > 4 * 1024 * 1024 || /[\x00-\x08\x0b\x0c\x0e-\x1f]/.test(text)) throw Error("report_size_or_encoding_invalid");
  const rows = []; let row = [], cell = "", quoted = false, closed = false;
  function field() { if (cell.length > 16000 || row.length >= 60) throw Error("report_field_limit"); row.push(cell); cell = ""; closed = false; }
  function line() { field(); if (row.some(x => x !== "")) rows.push(row); row = []; if (rows.length > 2001) throw Error("report_row_limit"); }
  text = text.replace(/^\uFEFF/, "");
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (quoted) {
      if (c === '"' && text[i + 1] === '"') { cell += '"'; i++; }
      else if (c === '"') { quoted = false; closed = true; } else cell += c;
    } else if (c === '"' && cell === "" && !closed) quoted = true;
    else if (c === "\t") field();
    else if (c === "\n") line();
    else if (c === "\r" && text[i + 1] === "\n") { line(); i++; }
    else { if (closed || c === '"' || c === "\r") throw Error("report_tsv_invalid"); cell += c; }
    if (cell.length > 16000) throw Error("report_field_limit");
  }
  if (quoted) throw Error("report_tsv_invalid");
  if (cell || row.length || closed) line();
  if (rows.length < 2) throw Error("report_empty_or_unavailable");
  return rows;
}
module.exports = {readReportTsv};
