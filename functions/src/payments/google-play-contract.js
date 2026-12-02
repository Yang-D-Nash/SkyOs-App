"use strict";
const {createHash} = require("node:crypto");
const PACKAGE = "com.nash.skyos";
const hash = value => createHash("sha256").update(value, "utf8").digest("hex");
const accountHash = uid => hash(uid);
const tokenHash = (packageName, token) => hash(`${packageName}:${token}`);
function assertPackage(packageName) {
  if (packageName !== PACKAGE) throw Object.assign(new Error("Unbekanntes App-Paket."), {code: "invalid-argument"});
}
module.exports = {PACKAGE, hash, accountHash, tokenHash, assertPackage};
