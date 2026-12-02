import Foundation

enum AppLocalized { static func text(_ key: String, fallback: String) -> String { fallback } }
@MainActor private final class DeferredReply {
    var continuation: CheckedContinuation<String, Error>?
    var calls = 0
    func send() async throws -> String { calls += 1; return try await withCheckedThrowingContinuation { continuation = $0 } }
    func finish(_ value: String) { continuation?.resume(returning: value); continuation = nil }
}
@main struct MembershipChecks {
    @MainActor static func main() async throws {
        var assertions = 0
        func check(_ value: Bool, _ label: String) { precondition(value, label); assertions += 1 }
        let data = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
        let root = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        check(MembershipBillingPeriod.monthly.matches(unit: "month", value: 1), "month exact")
        check(!MembershipBillingPeriod.yearly.matches(unit: "month", value: 1), "annual never falls back to monthly")
        check(MembershipBillingPeriod.yearly.matches(unit: "year", value: 1), "year exact")
        check(MembershipBillingPeriod.yearly.matches(unit: "month", value: 12), "12 months")
        for unit in ["day", "week", "unknown"] { check(!MembershipBillingPeriod.yearly.matches(unit: unit, value: 1), "unsupported period") }
        check(!MembershipCatalogPolicy.uniqueIDs(["a", "a"]) && !MembershipCatalogPolicy.uniqueIDs([]), "no ambiguous mappings")
        check(MembershipCatalogPolicy.validAppID("123456"), "positive Apple ID")
        check(!MembershipCatalogPolicy.validAppID("0") && !MembershipCatalogPolicy.validAppID("-1") && !MembershipCatalogPolicy.validAppID("١٢") && !MembershipCatalogPolicy.validAppID(""), "invalid Apple ID blocks store launch")
        check(MembershipCatalogPolicy.safeGroups(["group", "group"]), "one subscription group")
        check(!MembershipCatalogPolicy.safeGroups(["g1", "g2"]) && !MembershipCatalogPolicy.safeGroups([""]) && !MembershipCatalogPolicy.safeGroups([]), "no split or unknown group")
        let intent = MembershipPurchaseIntent(accountID: "A", requestID: UUID().uuidString, provider: "app_store", plan: "creator", period: "yearly", productID: "creator.year")
        var response: [String: Any] = intent.payload; response["launchAllowed"] = true
        check(intent.accepts(response), "exact fresh admission")
        for key in intent.payload.keys {
            var wrong = response; wrong[key] = "other"; check(!intent.accepts(wrong), "reject wrong admission field")
            wrong.removeValue(forKey: key); check(!intent.accepts(wrong), "reject absent admission field")
        }
        response["launchAllowed"] = false; check(!intent.accepts(response), "replay never launches")
        response.removeValue(forKey: "launchAllowed"); check(!intent.accepts(response), "unknown never launches")
        response["launchAllowed"] = 1; check(!intent.accepts(response), "number is not launch permission")
        response["launchAllowed"] = "true"; check(!intent.accepts(response), "text is not launch permission")
        let unicodeIntent = MembershipPurchaseIntent(accountID: "é", requestID: "id", provider: "app_store", plan: "creator", period: "yearly", productID: "sku")
        var unicodeResponse: [String: Any] = unicodeIntent.payload; unicodeResponse["launchAllowed"] = true; unicodeResponse["accountID"] = "e\u{0301}"
        check(!unicodeIntent.accepts(unicodeResponse), "account identity is exact, not Unicode-normalized")
        for row in root["statuses"] as! [[String: Any]] {
            let status = row["value"] as! String
            check(MembershipFlowPolicy.isActive(status) == (row["active"] as! Bool), "active status")
            check(MembershipFlowPolicy.mayFinishReceipt(status: status) == (row["finish"] as! Bool), "finish only reconciled receipt")
            if !(row["active"] as! Bool) { check(!MembershipFlowPolicy.purchaseMessage(status: status, plan: "studio").contains("wurde serverseitig bestätigt"), "not a false activation") }
        }
        for row in root["mapping"] as! [[String: Any]] {
            check(MembershipFlowPolicy.canSell(enabled: row["enabled"] as! Bool, ids: row["ids"] as! [String]) == (row["sell"] as! Bool), "explicit selling gate")
        }
        check(MembershipFlowPolicy.hasMapping(["creator", "studio"]), "paused still maps restores")
        for role in ["user", "subadmin", "admin", "owner", "unknown"] {
            check(MembershipFlowPolicy.mayPurchase(role: role) == ["user", "subadmin"].contains(role), "staff and unknown accounts cannot start self-pay")
        }
        check(MembershipFlowPolicy.purchaseMessage(status: "active", plan: "studio").hasPrefix("Studio"), "canonical plan")
        check(!MembershipFlowPolicy.purchaseMessage(status: "active", plan: nil).contains("Creator"), "unknown plan not invented")
        check(MembershipFlowPolicy.entitlementDecision(configured: false, verified: false, accountMatches: false, signed: false) == .ignore, "unrelated product")
        check(MembershipFlowPolicy.entitlementDecision(configured: true, verified: true, accountMatches: true, signed: true) == .include, "matching verified receipt")
        for inputs in [(false, true, true), (true, false, true), (true, true, false)] {
            check(MembershipFlowPolicy.entitlementDecision(configured: true, verified: inputs.0, accountMatches: inputs.1, signed: inputs.2) == .review, "unknown receipt must not become empty entitlement list")
        }
        check(MembershipFlowPolicy.restoreMessage(statuses: []).contains("Keine passenden"), "empty restore not activation")
        check(MembershipFlowPolicy.restoreMessage(statuses: [" pending "]).contains("wartet"), "pending restore")
        var gate = MembershipOperationGate()
        let old = gate.begin(context: "A:1:config1", id: "first")!
        check(gate.begin(context: "A:1:config1", id: "double") == nil, "synchronous duplicate rejected")
        check(!gate.accepts(old, context: "B:2:config1"), "foreign account")
        check(!gate.accepts(old, context: "A:3:config1"), "A-B-A")
        check(!gate.accepts(old, context: "A:1:config2"), "new config")
        gate.invalidate(); let next = gate.begin(context: "A:3:config1", id: "next")!
        check(!gate.end(old) && gate.active == next, "stale cleanup cannot clear new work")
        check(gate.end(next) && gate.active == nil, "matching cleanup")
        let unicode = gate.begin(context: "é:1", id: "unicode")!
        check(!gate.accepts(unicode, context: "e\u{0301}:1"), "Unicode account contexts remain byte-distinct")
        gate.invalidate()
        let window = MembershipSyncWindow<String>(); var context = "A:1"
        let first = DeferredReply()
        let send = Task { try await window.run(context: context, signature: "receipt", current: { context }, send: first.send) }
        for _ in 0..<1000 { if first.continuation != nil { break }; await Task.yield() }
        let joined = Task { try await window.run(context: "A:1", signature: "receipt", current: { context }, send: first.send) }
        for _ in 0..<50 { await Task.yield() }
        check(first.calls == 1 && window.isRunning, "identical sync is shared")
        do { _ = try await window.run(context: "A:1", signature: "different", current: { context }, send: first.send); check(false, "different receipt must wait") }
        catch { check(first.calls == 1, "foreign receipt not dispatched") }
        first.finish("active"); let firstResult = try await send.value; let joinedResult = try await joined.value
        check(firstResult == "active" && joinedResult == "active" && !window.isRunning, "shared result")
        let oldReply = DeferredReply()
        let oldWork = Task { try await window.run(context: "A:1", signature: "same", current: { context }, send: oldReply.send) }
        for _ in 0..<1000 { if oldReply.continuation != nil { break }; await Task.yield() }
        context = "B:2"; window.invalidate(); context = "A:3"
        let newReply = DeferredReply()
        let newWork = Task { try await window.run(context: "A:3", signature: "same", current: { context }, send: newReply.send) }
        for _ in 0..<1000 { if newReply.continuation != nil { break }; await Task.yield() }
        oldReply.finish("old")
        do { _ = try await oldWork.value; check(false, "stale response") } catch { check(window.isRunning, "old cleanup preserves new request") }
        newReply.finish("new"); let newResult = try await newWork.value
        check(newResult == "new" && !window.isRunning, "new request survives A-B-A")
        let cancelReply = DeferredReply()
        let cancelled = Task { try await window.run(context: "A:3", signature: "cancel", current: { context }, send: cancelReply.send) }
        for _ in 0..<1000 { if cancelReply.continuation != nil { break }; await Task.yield() }
        cancelled.cancel(); cancelReply.finish("not-published")
        do { _ = try await cancelled.value; check(false, "cancelled result") } catch { check(!window.isRunning, "cancelled outer request clears its scope") }
        for text in ["", "-1", "nan", "inf", "abc"] { check(text.adminNonNegativeAmount == nil, "unknown/invalid amount") }
        check("0".adminNonNegativeAmount == 0 && "19,99".adminNonNegativeAmount == 19.99, "existing amount semantics unchanged")
        print("Membership flows: \(assertions) assertions passed; real sync window, gates, status/mapping policies and formatter; no StoreKit/Firebase initialized.")
    }
}
