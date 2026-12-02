"use strict";
const {readOwnerNetReports, readOwnerNetReport} = require("./owner-net-review-reader");
const {createAppleAllocationApproval} = require("./apple-allocation-approval");
// Not exported from index. Future callable wiring must also enforce App Check and deployment gates.
function createOwnerNetReviewHandler(deps) {
  if (deps.enabled !== true) return async () => ({schemaVersion: 1, status: "unavailable"});
  const approve = createAppleAllocationApproval(deps);
  return async request => {
    if (!request.auth?.uid || !request.app?.appId) throw Error("owner_net_authenticated_app_required");
    const actorUid = request.auth.uid, body = request.data || {};
    if (body.actorUid != null || body.uid != null) throw Error("owner_net_client_actor_forbidden");
    if (body.action === "list") return readOwnerNetReports(deps, actorUid);
    if (body.action === "inspect") return readOwnerNetReport(deps, actorUid, body.reportKey);
    if (body.action !== "approve") throw Error("owner_net_action_invalid");
    const at = body.reviewedAtMillis, now = (deps.now || Date.now)();
    if (!Number.isSafeInteger(at) || at <= 0 || at > now || now - at >= 300000) throw Error("owner_net_review_expired");
    const result = await approve({actorUid, reportKey: body.reportKey, expectedReportHash: body.reportHash,
      expectedPolicyRevision: body.policyRevision, expectedPolicyHash: body.policyHash, expectedAiPolicyHash: body.aiPolicyHash,
      requestId: body.requestId, acknowledgePooledFinancing: body.acknowledgePooledFinancing,
      acknowledgeNotBankPayout: body.acknowledgeNotBankPayout});
    return {schemaVersion: 1, status: result.status, reportKey: body.reportKey, requestId: body.requestId, credited: false};
  };
}
module.exports = {createOwnerNetReviewHandler};
