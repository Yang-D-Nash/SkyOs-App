import Foundation

@MainActor private final class MemoryConfiguration: StoreProductConfigurationServing {
    var raw: [String: Any]? = ["enabled": false, "iosCreatorYearlyProductId": "keep-yearly", "future": ["keep": true]]
    var expected: [String: Any]?
    var loads = 0, saves = 0
    var failSave = false
    var wait: CheckedContinuation<Void, Never>?
    var pauses = false
    var loadWait: CheckedContinuation<Void, Never>?
    var pausesLoad = false
    func load() async throws -> StoreProductConfigurationSnapshot {
        loads += 1; expected = raw
        let value = try StoreProductConfiguration.decode(raw ?? [:])
        if pausesLoad { await withCheckedContinuation { loadWait = $0 } }
        return .init(draft: value, token: "loaded")
    }
    func save(_ draft: StoreProductConfiguration, expectedToken: String) async throws {
        saves += 1
        if pauses { await withCheckedContinuation { wait = $0 } }
        if failSave { throw NSError(domain: "fake", code: 1) }
        precondition(expectedToken == "loaded")
        raw = try StoreProductConfigurationMutation.prepare(current: raw, expected: expected, draft: draft)
    }
}

@main struct LocalConfigurationChecks {
    @MainActor static func main() async throws {
        var assertions = 0
        func check(_ value: Bool, _ label: String) { precondition(value, label); assertions += 1 }
        for raw in ["https://store/item", "white space", "ä", String(repeating: "x", count: 201)] {
            check(StoreProductConfiguration(values: ["iosCreatorProductId": raw]).issue != nil, "invalid ID")
        }
        check(StoreProductConfiguration().issue == nil, "paused blank allowed")
        check(StoreProductConfiguration(enabled: true).issue != nil, "active incomplete blocked")
        for raw in ["0", "000", "12.3", "-1", "١٢"] { check(StoreProductConfiguration(values: ["iosAppAppleId": raw]).issue != nil, "Apple ID") }
        check(StoreProductConfiguration(values: ["iosAppAppleId": " 12345 "]).issue == nil, "trim")
        check(StoreProductConfiguration(values: ["creatorPriceId": "wrong"]).issue != nil, "price prefix")
        check(StoreProductConfiguration(values: ["iosCreatorProductId": "same", "iosStudioProductId": "same"]).issue != nil, "distinct plans")
        check(StoreProductConfiguration(values: ["iosCreatorProductId": "same", "iosCreatorYearlyProductId": "same"]).issue != nil, "iOS periods need separate IDs")
        check(StoreProductConfiguration(values: ["androidCreatorYearlyProductId": "same", "androidStudioYearlyProductId": "same"]).issue != nil, "Play annual plans distinct")
        check(StoreProductConfiguration(values: ["androidCreatorProductId": "same", "androidCreatorYearlyProductId": "same"]).issue == nil, "Play period-specific base plans supported")
        check(StoreProductConfiguration(values: ["androidCreatorYearlyProductId": "same", "androidStudioProductId": "same"]).issue != nil, "Play cross-period collision blocked")
        check(!StoreProductConfigurationMutation.same(["enabled": true], ["enabled": 1]), "bool is not number")
        check(!StoreProductConfigurationMutation.same(nil, [:]), "absent not empty")
        for data: [String: Any] in [["enabled": 1], ["enabled": NSNull()], ["iosCreatorProductId": 12], ["iosAppAppleId": true]] {
            check((try? StoreProductConfiguration.decode(data)) == nil, "malformed config rejected")
        }
        check(try StoreProductConfiguration.decode(["iosAppAppleId": 12345]).values["iosAppAppleId"] == "12345", "legacy Apple numeric ID")
        let service = MemoryConfiguration(); var epoch = 0
        let store = StoreProductConfigurationStore(service: service, isCurrent: { epoch == 0 })
        await store.load(); check(service.loads == 1 && !store.dirty, "loaded")
        var draft = store.draft; draft.values["iosCreatorProductId"] = " com.sky.creator "
        store.edit(draft); await store.load(); check(service.loads == 1 && store.dirty, "reload cannot discard implicitly")
        service.failSave = true; await store.save(); check(store.draft == draft && store.dirty, "failed save retains raw input")
        service.failSave = false; service.raw?["future"] = "changed"
        await store.save(); check(store.dirty && store.loaded != nil, "stale config retains draft")
        await store.load(discard: true); check(!store.dirty && service.loads == 2, "explicit reload")
        draft = store.draft; draft.values["iosCreatorProductId"] = "com.sky.creator"; store.edit(draft)
        service.pauses = true
        let pending = Task { await store.save() }
        for _ in 0..<1000 { if service.wait != nil { break }; await Task.yield() }
        check(store.busy && service.wait != nil, "write suspended")
        let saves = service.saves; await store.save(); check(service.saves == saves, "duplicate prevented")
        var newer = draft; newer.values["iosCreatorProductId"] = "not-during-save"; store.edit(newer)
        check(store.draft == draft, "inflight draft frozen")
        service.wait?.resume(); service.wait = nil; await pending.value
        check(store.loaded == nil && !store.canSave, "success requires fresh snapshot")
        check(service.raw?["iosCreatorYearlyProductId"] as? String == "keep-yearly", "annual mapping retained")
        check(service.raw?["future"] as? String == "changed", "unknown field retained")
        service.pauses = false; await store.load(); draft = store.draft; draft.values["iosCreatorProductId"] = "next"; store.edit(draft)
        service.pauses = true; let stale = Task { await store.save() }
        for _ in 0..<1000 { if service.wait != nil { break }; await Task.yield() }
        epoch = 1; store.invalidate(); epoch = 0
        service.wait?.resume(); service.wait = nil; await stale.value
        check(store.invalidated && store.loaded == nil && store.draft.values.isEmpty, "A-B-A cannot restore old success")
        let loadingService = MemoryConfiguration(); loadingService.pausesLoad = true
        var active = true; let loading = StoreProductConfigurationStore(service: loadingService, isCurrent: { active })
        let oldLoad = Task { await loading.load() }
        for _ in 0..<1000 { if loadingService.loadWait != nil { break }; await Task.yield() }
        active = false; loading.invalidate(); active = true
        loadingService.loadWait?.resume(); loadingService.loadWait = nil; await oldLoad.value
        check(loading.invalidated && loading.loaded == nil, "stale load cannot repopulate state")
        let cancelService = MemoryConfiguration(); let cancelled = StoreProductConfigurationStore(service: cancelService, isCurrent: { true })
        await cancelled.load(); var cancelledDraft = cancelled.draft; cancelledDraft.values["iosCreatorProductId"] = "cancelled"; cancelled.edit(cancelledDraft)
        cancelService.pauses = true; let cancelledSave = Task { await cancelled.save() }
        for _ in 0..<1000 { if cancelService.wait != nil { break }; await Task.yield() }
        cancelledSave.cancel(); cancelService.wait?.resume(); cancelService.wait = nil; await cancelledSave.value
        check(!cancelled.busy && cancelled.dirty && cancelled.loaded != nil, "cancellation cannot publish success even if transport returns")
        check(cancelled.message?.contains("unterbrochen") == true, "cancelled write is uncertain, not failed payment")
        for old in [true, false] { for new in [true, false] {
            check(CategoryReferenceSummary.needsHideConfirmation(wasVisible: old, willBeVisible: new) == (old && !new), "hide confirmation")
        } }
        check(CategoryReferenceSummary(names: [], complete: false).message.contains("gesperrt"), "unknown not zero")
        check(CategoryReferenceSummary(names: ["A", "B", "C", "archived"], complete: true).message.contains("4 zugeordnete"), "all references counted")
        check(!CategoryReferenceSummary(names: ["A", "B", "C", "archived"], complete: true).message.contains("C, archived"), "bounded names")
        print("Store-product/category: \(assertions) assertions passed; actual store + mutation, memory transport, no SDK/network.")
    }
}
