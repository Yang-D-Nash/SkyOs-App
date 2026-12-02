"use strict";
const {paidAiWindow,evaluatePaidAiReservation,paidRequestKey} = require('./paid-ai-policy');
const {prepareAllocation} = require('./paid-ai-allocation-store');

/** Prepare all reads first; commit into the same transaction as the existing daily/global counters. */
async function preparePaidAiReservation({transaction,firestore,uid,request,enabled,now,requireFunding=false}) {
  if (enabled !== true) return requireFunding ? {allowed:false,reason:'paid_policy_not_enabled'} : {allowed:true,disabled:true,commit() {}};
  const policyRef = firestore.doc('adminConfig/aiPaidPolicy');
  const entitlementRef = firestore.doc(`users/${uid}/entitlements/ai`);
  const lifecycleRef = firestore.doc(`accountCommerceLifecycle/${uid}`);
  const userRef = firestore.doc(`users/${uid}`);
  const [config,entitlement,lifecycle,user] = await transaction.getAll(policyRef,entitlementRef,lifecycleRef,userRef);
  if (!user.exists || lifecycle.exists && lifecycle.data().status !== 'active')
    return {allowed:false,reason:'paid_account_unavailable'};
  if (!config.exists || config.data().enabled !== true) return {allowed:false,reason:'paid_policy_not_enabled'};
  const state = entitlement.data() || {};
  if (config.data().schemaVersion === 2) {
    if (typeof request.requestId !== 'string' || !/^[a-zA-Z0-9_.:-]{1,120}$/.test(request.requestId))
      return {allowed:false,reason:'paid_request_invalid'};
    return prepareAllocation({transaction,firestore,uid,request,policy:config.data(),entitlement:state,now,requireFunding});
  }
  if (requireFunding) return {allowed:false,reason:'paid_funding_requires_schema2'};
  const window = paidAiWindow(state,now);
  if (!window) return {allowed:false,reason:'paid_period_unverified'};
  if (typeof request.requestId !== 'string' || !/^[a-zA-Z0-9_.:-]{1,120}$/.test(request.requestId))
    return {allowed:false,reason:'paid_request_invalid'};
  // Fixed root per account: retries stay blocked even across renewal or policy changes.
  const requestRef = firestore.doc(`users/${uid}/aiPaidRequests/${paidRequestKey(request.requestId)}`);
  const ledgerRef = firestore.doc(`users/${uid}/aiPaidBudgets/${window.id}`);
  const [ledger,prior] = await transaction.getAll(ledgerRef,requestRef);
  const result = evaluatePaidAiReservation({...request,policy:config.data(),entitlement:state,ledger:ledger.data(),
    priorRequest:prior.data(),now});
  if (!result.allowed) return result;
  return {...result,commit() {
    transaction.set(ledgerRef,result.ledger);
    transaction.create(requestRef,result.reservation);
    // Conflicts with deletion are serialized by the same lifecycle document.
    transaction.set(lifecycleRef,{status:'active'}, {merge:true});
  }};
}

module.exports = {preparePaidAiReservation};
