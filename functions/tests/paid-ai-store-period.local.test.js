"use strict";
const test=require('node:test');
const assert=require('node:assert/strict');
const {resolveAppStoreSubscriptionState}=require('../src/payments/app-store-subscriptions');
const now=Date.UTC(2026,9,25);
const purchase=Date.UTC(2026,9,10);
const expires=Date.UTC(2026,10,10);
const transaction=(extra={})=>({plan:'creator',environment:'Production',payload:{
  productId:'creator.monthly',transactionId:'local-fixture',purchaseDate:purchase,expiresDate:expires,...extra}});
test('uses current signed transaction purchase date, not original subscription start or calendar day',()=>{
  const state=resolveAppStoreSubscriptionState([transaction({originalPurchaseDate:Date.UTC(2025,0,1)})],now);
  assert.equal(state.currentPeriodStartEpochSeconds,purchase/1000);
  assert.equal(state.currentPeriodEndEpochSeconds,expires/1000);
});
test('missing or future purchase date cannot produce a fabricated budget period',()=>{
  for(const value of [0,now+1000]){
    assert.equal(resolveAppStoreSubscriptionState([transaction({purchaseDate:value})],now).currentPeriodStartEpochSeconds,null);
  }
});
test('revoked and expired store states cannot become active budget periods',()=>{
  assert.equal(resolveAppStoreSubscriptionState([transaction({revocationDate:now-1000})],now).status,'canceled');
  assert.equal(resolveAppStoreSubscriptionState([transaction({expiresDate:now-1000})],now).status,'expired');
});
