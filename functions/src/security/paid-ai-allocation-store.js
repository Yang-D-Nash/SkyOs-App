"use strict";
const {allocationContext, evaluateAllocation} = require("./paid-ai-allocation");
const {hash} = require("./paid-ai-period");
const {evaluateFundedReservation, receiptKey} = require("./paid-ai-funding-policy");
const {readAppleFundedSource} = require("./apple-funded-source-guard");
// Called inside the existing AI authorization transaction, before any model call or write.
async function prepareAllocation({transaction, firestore, uid, request, policy, entitlement, now, requireFunding = false}) {
  const root = firestore.doc(`users/${uid}`);
  const anchorRef = root.collection("aiPaidContracts").doc("anchor");
  const anchor = await transaction.get(anchorRef);
  // Never silently migrate spent schema-1 budgets to an empty schema-2 account.
  if (!anchor.exists) {
    const old = await transaction.get(root.collection("aiPaidBudgets").limit(1));
    if (!old.empty) return {allowed: false, reason: "paid_terms_migration_required"};
  }
  const context = allocationContext({policy, entitlement, anchor: anchor.data(), now});
  if (!context.allowed) return context;
  const monthRef = root.collection("aiPaidBudgets").doc(context.window.id);
  const termRef = root.collection("aiPaidTermBudgets").doc(context.termID);
  const termsRef = root.collection("aiPaidTerms").doc(context.termID);
  const requestRef = root.collection("aiPaidRequests").doc(hash(request.requestId));
  const [monthly, term, terms, prior] = await transaction.getAll(monthRef, termRef, termsRef, requestRef);
  const result = evaluateAllocation({context, monthly: monthly.data(), termLedger: term.data(), priorTerms: terms.data(),
    priorRequest: prior.data(), request, now});
  if (!result.allowed) return result;
  let financed, fundingRef;
  if (requireFunding) {
    fundingRef = root.collection("aiPaidFunding").doc(context.termID);
    const [funding, claim] = await transaction.getAll(fundingRef, firestore.doc(`aiFundingReceiptClaims/${receiptKey(context.period)}`));
    let appleSourceApproved = false;
    if (claim.data()?.source === "apple_aggregate_allocation") {
      const approved = await readAppleFundedSource({transaction, firestore, uid, funding: funding.data(), context, policy, now});
      if (!approved.allowed) return approved;
      appleSourceApproved = true;
    }
    financed = evaluateFundedReservation({funding: funding.data(), claim: claim.data(), uid, context,
      amount: result.reservation.reservedEurMicros, now, appleSourceApproved});
    if (!financed.allowed) return financed;
  }
  return {...result, commit() {
    if (!anchor.exists) transaction.create(anchorRef, context.anchor);
    if (!terms.exists) transaction.create(termsRef, context.terms);
    transaction.set(monthRef, result.ledger); transaction.set(termRef, result.termLedger);
    transaction.create(requestRef, result.reservation);
    if (financed) transaction.set(fundingRef, financed.next);
    transaction.set(firestore.doc(`accountCommerceLifecycle/${uid}`), {status: "active"}, {merge: true});
  }};
}
module.exports = {prepareAllocation};
