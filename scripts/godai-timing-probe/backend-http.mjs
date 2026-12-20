#!/usr/bin/env node
// Isolated Firebase v2 HTTP transport with synthetic ports; never load the Firebase entrypoint.
import assert from "node:assert/strict";
import {once} from "node:events";
import {request as httpRequest} from "node:http";
import {createRequire} from "node:module";

const requireFunctions = createRequire(new URL("../../functions/package.json", import.meta.url));
const express = requireFunctions("express");
const {onCall, HttpsError} = requireFunctions("firebase-functions/v2/https");
const {createAiTextCallableHandler} = requireFunctions("./src/ai/text-callable.js");

const host = "127.0.0.1";
const route = "/generateAiText";
const fixtures = Object.freeze({deltas: ["Synthetic ", "response."], reply: "Synthetic response."});
const usage = Object.freeze({
  kind: "text", featureClass: "text", remainingForKind: 4, limitForKind: 5,
  remainingForLevel: 4, limitForLevel: 5, aiLevel: "standard", historyRetentionDays: 7,
});
let ms = 100;
let denied = false;
let freeRouteAvailable = true;
let gatewayCalls = 0;
let quotaCalls = 0;
let workspaceRecords = 0;
let refunds = 0;
const timingRows = [];
const chunkGates = fixtures.deltas.map(() => {
  let release;
  const received = new Promise((resolve) => { release = resolve; });
  return {received, release};
});

const ports = {
  assertCallableSecurity: async (req) => {
    assert.equal(req.auth, undefined);
    assert.equal(req.app, undefined);
    assert.equal(req.rawRequest.headers.authorization, undefined);
    assert.equal(req.rawRequest.headers["x-firebase-appcheck"], undefined);
    ms = 108;
  },
  assertAccountWritesAllowed: async () => {},
  loadAiRuntimeSettings: async () => ({bot: {killSwitchEnabled: false}}),
  parseInput: (data) => data,
  normalizeAiExperienceLevel: () => "standard",
  resolveAiTextModelForLevel: () => "fixture-model",
  freeAiRoute: (kind) => freeRouteAvailable && kind === "chat",
  paidAiFallbackAllowed: () => false,
  resolveWorkspace: async () => {
    ms = 116;
    return {context: "", record: async () => { workspaceRecords += 1; ms = 232; }};
  },
  authorizeAiUsage: async (request) => {
    quotaCalls += 1;
    assert.equal(request.zeroCostRoute, true);
    assert.equal(request.estimatedCostMicros, 0);
    assert.equal(request.accountWritesChecked, true);
    ms = 125;
    if (denied) throw new HttpsError("permission-denied", "Synthetic denial");
    return usage;
  },
  generateAiTextReply: async ({timing, onChunk}) => {
    gatewayCalls += 1;
    ms = 140;
    timing?.mark("context");
    if (onChunk) {
      for (let index = 0; index < fixtures.deltas.length; index += 1) {
        ms = index === 0 ? 180 : 210;
        await onChunk({delta: fixtures.deltas[index]});
        // A final-buffer-only transport cannot pass: it must publish each chunk before continuing.
        await chunkGates[index].received;
      }
    }
    ms = 220;
    timing?.mark("gateway");
    return {reply: fixtures.reply, decision: {state: "complete"}};
  },
  refundAiTextUsage: async () => { refunds += 1; },
  constants: {
    textKind: "text",
    textFeatureClass: "text",
    textRouteReservation: 1,
    paidFallbackOffMessage: "Synthetic paid fallback disabled",
  },
  HttpsError,
  nonEmptyString: (value) => typeof value === "string" ? value.trim() : "",
  aiLevelRequestWeightMultiplier: () => 1,
};

const handler = createAiTextCallableHandler(ports, {
  env: {FUNCTIONS_EMULATOR: "true", GODAI_LOCAL_TIMING: "1"},
  now: () => ms,
  write: (row) => { timingRows.push(row); },
});

function callLocal(port, {streaming = false} = {}) {
  return new Promise((resolve, reject) => {
    const body = JSON.stringify({data: {prompt: "No private content", mode: "general", aiLevel: "standard"}});
    const req = httpRequest({
      host, port, path: route, method: "POST", agent: false, signal: AbortSignal.timeout(4_000),
      headers: {
        "Content-Type": "application/json",
        "Content-Length": Buffer.byteLength(body),
        Accept: streaming ? "text/event-stream" : "application/json",
      },
    }, (res) => {
      const frames = [];
      let pending = "";
      res.setEncoding("utf8");
      res.on("data", (chunk) => {
        pending += chunk;
        if (!streaming) return;
        try {
          let index;
          while ((index = pending.indexOf("\n\n")) !== -1) {
            const event = pending.slice(0, index);
            pending = pending.slice(index + 2);
            assert.ok(event.startsWith("data: "));
            const frame = JSON.parse(event.slice(6));
            const position = frames.push(frame) - 1;
            if (position < chunkGates.length) {
              assert.deepEqual(frame, {message: {delta: fixtures.deltas[position]}});
              chunkGates[position].release();
            }
          }
        } catch (error) {
          req.destroy(error);
          reject(error);
        }
      });
      res.once("error", reject);
      res.once("end", () => {
        try {
          if (streaming) assert.equal(pending, "");
          resolve({status: res.statusCode, payload: streaming ? frames : JSON.parse(pending)});
        } catch (error) {
          reject(error);
        }
      });
    });
    req.once("error", reject);
    req.end(body);
  });
}

const app = express();
app.post(route, express.json({limit: "4kb"}), onCall({}, handler));
const server = app.listen(0, host);
try {
  await once(server, "listening");
  assert.equal(server.address().address, host);
  const {port} = server.address();

  const streamed = await callLocal(port, {streaming: true});
  assert.equal(streamed.status, 200);
  assert.equal(streamed.payload.length, 3);
  const finalFrame = streamed.payload[2];
  assert.equal(finalFrame.result?.reply, fixtures.reply);
  assert.deepEqual(Object.keys(finalFrame), ["result"]);
  assert.equal(gatewayCalls, 1);
  assert.equal(workspaceRecords, 1);

  ms = 100;
  const completed = await callLocal(port);
  assert.equal(completed.status, 200);
  assert.deepEqual(completed.payload, finalFrame);
  assert.equal(gatewayCalls, 2);
  assert.equal(workspaceRecords, 2);

  ms = 100;
  denied = true;
  const rejected = await callLocal(port);
  assert.equal(rejected.status, 403);
  assert.equal(rejected.payload.error.status, "PERMISSION_DENIED");
  assert.equal(gatewayCalls, 2);
  assert.equal(workspaceRecords, 2);
  assert.equal(quotaCalls, 3);
  assert.equal(refunds, 0);

  ms = 100;
  freeRouteAvailable = false;
  const noFreeRoute = await callLocal(port);
  assert.equal(noFreeRoute.status, 503);
  assert.equal(noFreeRoute.payload.error.status, "UNAVAILABLE");
  assert.equal(quotaCalls, 3, "The paid-fallback gate must run before quota reservation");
  assert.equal(gatewayCalls, 2);
  assert.equal(workspaceRecords, 2);

  const base = {scope: "callable_emulator", security_ms: 8, workspace_ms: 16};
  assert.deepEqual(timingRows, [
    {...base, admission_ms: 25, context_ms: 40, gateway_ms: 120, first_chunk_ms: 80,
      complete_ms: 132, total_ms: 132, outcome: "completed"},
    {...base, admission_ms: 25, context_ms: 40, gateway_ms: 120, first_chunk_ms: null,
      complete_ms: 132, total_ms: 132, outcome: "completed"},
    {...base, admission_ms: null, context_ms: null, gateway_ms: null, first_chunk_ms: null,
      complete_ms: null, total_ms: 25, outcome: "failed"},
    {...base, security_ms: null, workspace_ms: null, admission_ms: null, context_ms: null, gateway_ms: null,
      first_chunk_ms: null, complete_ms: null, total_ms: 8, outcome: "failed"},
  ]);
  console.log("Godai callable HTTP fixture: incremental SSE, JSON completion, admission denial, and paid-fallback gate verified.");
  for (const row of timingRows) console.log(JSON.stringify(row));
} finally {
  for (const gate of chunkGates) gate.release();
  server.closeAllConnections();
  await new Promise((resolve) => server.close(resolve));
}
