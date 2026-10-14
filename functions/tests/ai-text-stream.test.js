"use strict";
const test = require("node:test");
const assert = require("node:assert/strict");
const {streamAiText, runAuthorizedAiText, deliverAiTextChunk} = require("../src/security/ai-text-stream");

test("chunk delivery checks disconnect but accepts backpressure", async () => {
  let calls = 0;
  const controller = new AbortController();
  const response = {signal: controller.signal, sendChunk: async () => { calls++; return false; }};
  await deliverAiTextChunk(response, {delta: "first"});
  assert.equal(calls, 1);
  controller.abort();
  await assert.rejects(deliverAiTextChunk(response, {delta: "late"}), /disconnected/);
  assert.equal(calls, 1);
  const duringDelivery = new AbortController();
  await assert.rejects(deliverAiTextChunk({signal: duringDelivery.signal,
    sendChunk: async () => { duringDelivery.abort(); return true; }}, {delta: "first"}), /disconnected/);
});

test("authorization rejection cannot start generation", async () => {
  let calls = 0;
  await assert.rejects(runAuthorizedAiText({authorize: async () => { throw new Error("budget denied"); },
    generate: async () => { calls++; }}), /budget denied/);
  assert.equal(calls, 0);
});

test("generation failure does not repeat authorization or generation", async () => {
  let authorizations = 0; let generations = 0;
  await assert.rejects(runAuthorizedAiText({authorize: async () => { authorizations++; return {remaining: 4}; },
    generate: async (usage) => {
      generations++; assert.equal(usage.remaining, 4); throw new Error("disconnected");
    }}), /disconnected/);
  assert.equal(authorizations, 1); assert.equal(generations, 1);
});

test("streams provider deltas before the final result", async () => {
  const chunks = [];
  const result = await streamAiText({request: {prompt: "local"},
    generateStream: () => ({stream: (async function* () {
      yield {text: "Hello "}; yield {text: ""}; yield {text: "world"};
      assert.deepEqual(chunks, [{delta: "Hello "}, {delta: "world"}]);
    })(), response: Promise.resolve({text: "Hello world"})}),
    onChunk: async (chunk) => { chunks.push(chunk); }});
  assert.equal(result, "Hello world");
});
test("delivery failure propagates without starting a second generation", async () => {
  let calls = 0;
  await assert.rejects(streamAiText({request: {}, generateStream: () => {
    calls++;
    return {stream: (async function* () { yield {text: "partial"}; })(),
      response: Promise.resolve({text: "final"})};
  }, onChunk: async () => { throw new Error("client disconnected"); }}), /client disconnected/);
  assert.equal(calls, 1);
});
test("empty final answer is not reported as success", async () => {
  await assert.rejects(streamAiText({request: {},
    generateStream: () => ({stream: (async function* () {})(), response: Promise.resolve({text: " "})}),
    onChunk: async () => {}}), /without final text/);
});
