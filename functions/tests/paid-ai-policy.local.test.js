"use strict";
const test = require('node:test');
const assert = require('node:assert/strict');
const {estimatedAiUnitCost} = require('../src/security/estimated-ai-cost');
const {paidAiWindow,evaluatePaidAiReservation} = require('../src/security/paid-ai-policy');
const now = Date.UTC(2026,9,25);
const entitlement = {plan:'creator',provider:'app_store',environment:'Production',productId:'creator.monthly',status:'active',
  policyRevision:'reviewed_v1',periodStartEpochSeconds:Date.UTC(2026,9,10)/1000,
  periodEndEpochSeconds:Date.UTC(2026,10,10)/1000};
const policy = {enabled:true,schemaVersion:1,revision:'reviewed_v1',currency:'EUR',
  plans:{creator:{productIds:['creator.monthly'],budgetEurMicros:1000000,quotas:{text:100,visual:5,agent:0},
    routes:[{kind:'text',provider:'google_vertex',model:'local-fake',minimumReservationEurMicros:12000}]}}};
const request = overrides => ({policy,entitlement,kind:'text',requestId:'req-1',
  estimatedUnitMicros:12000,estimateCurrency:'EUR',expectedPlan:'creator',provider:'google_vertex',model:'local-fake',weight:1,now,...overrides});

test('missing/zero/low estimates cannot silently authorize free usage',()=>{
  for (const explicitMicros of [undefined,null,0,'0',false,1,-1,NaN])
    assert.equal(estimatedAiUnitCost({baseMicros:12000,explicitMicros}),12000);
});
test('server multipliers round conservatively and explicit amounts only raise the floor',()=>{
  assert.equal(estimatedAiUnitCost({baseMicros:1,providerPercent:101,modelPercent:101}),2);
  assert.equal(estimatedAiUnitCost({baseMicros:12000,providerPercent:130,explicitMicros:20000}),20000);
});
test('invalid prices and overflows fail closed',()=>{
  for (const baseMicros of [0,-1,null,'12000',1.5,Infinity])
    assert.throws(()=>estimatedAiUnitCost({baseMicros}),/ai_price_basis_invalid/);
  assert.throws(()=>estimatedAiUnitCost({baseMicros:Number.MAX_SAFE_INTEGER,providerPercent:10000}),/invalid/);
});
test('verified actual store window, not calendar month, determines usage window',()=>{
  const a=paidAiWindow(entitlement,now);
  const b=paidAiWindow(entitlement,Date.UTC(2026,10,1));
  assert.equal(a.id,b.id);
  for(const change of [{periodStartEpochSeconds:0},{periodStartEpochSeconds:'1'},
    {periodEndEpochSeconds:now/1000},{status:'expired'},{provider:'unknown'},{environment:'Sandbox'},{environment:''}])
    assert.equal(paidAiWindow({...entitlement,...change},now),null);
});
test('disabled policy does not impose new limits on existing subscribers',()=>{
  assert.deepEqual(evaluatePaidAiReservation(request({policy:{enabled:false}})),{allowed:true,disabled:true});
});
test('safe positive reservation with weighted units',()=>{
  const result=evaluatePaidAiReservation(request({weight:2}));
  assert.equal(result.allowed,true);
  assert.equal(result.ledger.reservedEurMicros,24000);
  assert.equal(result.ledger.counts.text,2);
  assert.equal(result.remainingUnits,98);
});
test('budget boundary allows equality, blocks the next reservation',()=>{
  const first=evaluatePaidAiReservation(request({estimatedUnitMicros:1000000}));
  assert.equal(first.allowed,true);
  const second=evaluatePaidAiReservation(request({ledger:first.ledger}));
  assert.equal(second.reason,'paid_period_budget_reached');
});
test('zero feature quota is a real prohibition, not an unlimited sentinel',()=>{
  assert.equal(evaluatePaidAiReservation(request({kind:'agent'})).reason,'paid_period_quota_reached');
});
test('duplicates never authorize a second generation',()=>{
  assert.equal(evaluatePaidAiReservation(request({priorRequest:{state:'reserved'}})).reason,'paid_request_already_reserved');
});
test('policy revision and product mapping protect existing-contract migration',()=>{
  assert.equal(evaluatePaidAiReservation(request({entitlement:{...entitlement,policyRevision:'old'}})).reason,'paid_terms_migration_required');
  assert.equal(evaluatePaidAiReservation(request({entitlement:{...entitlement,productId:'unknown'}})).reason,'paid_product_not_configured');
});
test('unknown currency, corrupt ledger and overflow do not bypass budget',()=>{
  assert.equal(evaluatePaidAiReservation(request({estimateCurrency:'USD'})).reason,'paid_estimate_unverified');
  assert.equal(evaluatePaidAiReservation(request({ledger:{currency:'USD'}})).reason,'paid_ledger_invalid');
  assert.equal(evaluatePaidAiReservation(request({estimatedUnitMicros:Number.MAX_SAFE_INTEGER,weight:2})).reason,'paid_estimate_unverified');
});
test('changing a policy revision does not erase same-window usage',()=>{
  const first=evaluatePaidAiReservation(request({weight:2}));
  const second=evaluatePaidAiReservation(request({policy:{...policy,revision:'reviewed_v2'},
    entitlement:{...entitlement,policyRevision:'reviewed_v2'},ledger:first.ledger}));
  assert.equal(second.allowed,true);
  assert.equal(second.ledger.reservedEurMicros,36000);
  assert.equal(second.ledger.counts.text,3);
});
test('unpriced routes and concurrent plan changes cannot reuse old provider authority',()=>{
  assert.equal(evaluatePaidAiReservation(request({provider:'manus'})).reason,'paid_route_not_priced');
  assert.equal(evaluatePaidAiReservation(request({model:'unpriced'})).reason,'paid_route_not_priced');
  assert.equal(evaluatePaidAiReservation(request({kind:'visual'})).reason,'paid_route_not_priced');
  assert.equal(evaluatePaidAiReservation(request({expectedPlan:'studio'})).reason,'paid_entitlement_changed');
});
test('monthly policy rejects annual or unknown periods',()=>{
  assert.equal(paidAiWindow({...entitlement,periodEndEpochSeconds:Date.UTC(2027,9,10)/1000},now),null);
});
test('route reservation floor wins over a lower server estimate',()=>{
  const result=evaluatePaidAiReservation(request({estimatedUnitMicros:1}));
  assert.equal(result.ledger.reservedEurMicros,12000);
});
