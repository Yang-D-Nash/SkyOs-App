#!/usr/bin/env node
// Standalone probe: no Functions entrypoint, Firebase emulators/SDK, or network.
import assert from "node:assert/strict";
import timingModule from "../../functions/src/ai/text-latency-timing.js";
import streamModule from "../../functions/src/security/ai-text-stream.js";

const {startAiTextLatencyTiming, withLocalAiTextTiming} = timingModule;
const {runAuthorizedAiText, deliverAiTextChunk} = streamModule;
const env = {FUNCTIONS_EMULATOR: "true", GODAI_LOCAL_TIMING: "1"};
const noClock = () => { throw new Error("Disabled instrumentation must not read the clock"); };
assert.equal(startAiTextLatencyTiming({env: {}, now: noClock}), null);
assert.equal(startAiTextLatencyTiming({env: {...env, FUNCTIONS_EMULATOR: "false"}, now: noClock}), null);
assert.equal(startAiTextLatencyTiming({env: {...env, GODAI_LOCAL_TIMING: "0"}, now: noClock}), null);
assert.equal(startAiTextLatencyTiming({env: {...env, K_SERVICE: "fixture"}, now: noClock}), null);
assert.equal(startAiTextLatencyTiming({env: {...env, K_REVISION: "fixture"}, now: noClock}), null);
const noOpResult = {};
const disabled = withLocalAiTextTiming((request, response, timing) => {
  assert.equal(timing, null);
  return noOpResult;
}, {env: {}, now: noClock});
assert.equal(disabled({}, {}), noOpResult);

let ms = 0;
const rows = [];
const options = {env, now: () => ms, write: (row) => rows.push(row)};
const response = {
  signal: {aborted: false},
  sendChunk: async () => { ms = 80; },
};

const completed = withLocalAiTextTiming(async (request, res, timing) => {
  ms = 9; timing.mark("security");
  ms = 15; timing.mark("workspace");
  const {result} = await runAuthorizedAiText({
    authorize: async () => { ms = 24; return {}; },
    generate: async () => {
      timing.mark("admission");
      ms = 40; timing.mark("context");
      ms = 72;
      await deliverAiTextChunk(res, {delta: "In-memory fixture"});
      timing.mark("first_chunk");
      ms = 91; timing.mark("first_chunk"); // A later chunk cannot overwrite the first.
      ms = 120; timing.mark("gateway");
      return noOpResult;
    },
  });
  ms = 132;
  return result;
}, options);
assert.equal(await completed({}, response), noOpResult);
assert.deepEqual(rows[0], {
  scope: "callable_emulator", security_ms: 9, workspace_ms: 15, admission_ms: 24,
  context_ms: 40, gateway_ms: 120, first_chunk_ms: 80, complete_ms: 132, total_ms: 132,
  outcome: "completed",
});

ms = 0;
const denied = new Error("Synthetic denial, never logged");
const rejected = withLocalAiTextTiming(async (request, res, timing) => {
  ms = 8; timing.mark("security");
  ms = 19; timing.mark("workspace");
  await runAuthorizedAiText({
    authorize: async () => { ms = 25; throw denied; },
    generate: async () => { throw new Error("Generation must not start"); },
  });
}, options);
await assert.rejects(rejected({}, response), (error) => error === denied);
assert.equal(rows[1].outcome, "failed");
assert.equal(rows[1].admission_ms, null);
assert.equal(rows[1].gateway_ms, null);
assert.equal(rows[1].complete_ms, null);

ms = 0;
const disconnected = {...response, signal: {aborted: true}};
const stopped = withLocalAiTextTiming(async (request, res, timing) => {
  ms = 45;
  await deliverAiTextChunk(res, {delta: "Not delivered"});
  timing.mark("first_chunk");
}, options);
await assert.rejects(stopped({}, disconnected));
assert.equal(rows[2].outcome, "cancelled");
assert.equal(rows[2].first_chunk_ms, null);
assert.equal(rows[2].complete_ms, null);
assert.equal(rows.length, 3);

for (const row of rows) console.log(JSON.stringify(row));
