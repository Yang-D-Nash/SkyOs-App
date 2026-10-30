"use strict";
const test = require('node:test');
const assert = require('node:assert/strict');
const {boundedTextRequest,resolveTextRouteModel,MODEL,RESERVATION_EUR_MICROS} = require('../src/security/vertex-text-route');
test('retired default maps to the single priced model; unpriced overrides are refused',()=>{
  assert.equal(resolveTextRouteModel('gemini-2.5-flash-lite'),MODEL);
  assert.equal(resolveTextRouteModel(MODEL),MODEL);
  assert.throws(()=>resolveTextRouteModel('gemini-3.8-flash'),/text_route_not_priced/);
});
test('request pins EU, output/thinking and excludes tools, temperature, candidates or fallback',()=>{
  const request=boundedTextRequest({modelName:MODEL,prompt:'Local only',maxOutputTokens:1400});
  assert.deepEqual(request.config,{location:'eu',maxOutputTokens:1024,thinkingConfig:{thinkingLevel:'MINIMAL',includeThoughts:false}});
  assert.equal(request.modelName,MODEL);
  assert.deepEqual(Object.keys(request).sort(),['config','modelName','prompt']);
});
test('full composed context is bounded by UTF-8 bytes, never silently truncated',()=>{
  boundedTextRequest({modelName:MODEL,prompt:'a'.repeat(32000),maxOutputTokens:300});
  for(const prompt of ['a'.repeat(32001),'界'.repeat(11000),'']) {
    assert.throws(()=>boundedTextRequest({modelName:MODEL,prompt,maxOutputTokens:300}),/text_context_limit/);
  }
  assert.throws(()=>boundedTextRequest({modelName:MODEL,prompt:'valid',maxOutputTokens:Infinity}),/text_output_invalid/);
});
test('reservation exceeds the documented bounded Standard-EU price with a 2-EUR/USD allowance',()=>{
  const maximumUsd=((32000+256)*0.33+1024*2.75)/1000000;
  assert.ok(RESERVATION_EUR_MICROS/1000000>maximumUsd*2);
});
