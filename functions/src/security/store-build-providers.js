"use strict";

const fs = require("node:fs");
const path = require("node:path");
const {Environment, SignedDataVerifier} = require("@apple/app-store-server-library");
const {GoogleAuth} = require("google-auth-library");

function createAppleStoreTransactionVerifier() {
  const roots = ["AppleIncRootCertificate.cer", "AppleRootCA-G2.cer", "AppleRootCA-G3.cer"]
      .map((file) => fs.readFileSync(path.join(__dirname, "../payments/apple-certs", file)));
  const verifier = new SignedDataVerifier(roots, true, Environment.PRODUCTION, "com.skydown.ios", 6761268946);
  return (evidence) => verifier.verifyAndDecodeAppTransaction(evidence);
}

function createPlayIntegrityDecoder() {
  const auth = new GoogleAuth({scopes: ["https://www.googleapis.com/auth/playintegrity"]});
  return async (evidence) => {
    const client = await auth.getClient();
    const {data} = await client.request({
      url: "https://playintegrity.googleapis.com/v1/com.nash.skyos:decodeIntegrityToken",
      method: "POST",
      data: {integrityToken: evidence},
      timeout: 5000,
    });
    return data?.tokenPayloadExternal;
  };
}

module.exports = {createAppleStoreTransactionVerifier, createPlayIntegrityDecoder};
