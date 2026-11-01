import Foundation

@MainActor private final class AdditionMemoryPersistence: CheckoutResumePersisting {
    var records: [String: CheckoutResumeRecord] = [:]
    var failSave = false
    var saves = 0
    var onSave: (() -> Void)?
    func load(uid: String) throws -> CheckoutResumeRecord? { records[uid] }
    func save(_ record: CheckoutResumeRecord) throws {
        if failSave { throw CheckoutResumeFailure.storage }
        records[record.ownerUID] = record
        saves += 1
        let callback = onSave
        onSave = nil
        callback?()
    }
    func remove(uid: String) throws { records.removeValue(forKey: uid) }
}

@main struct MerchCartAddChecks {
    @MainActor static func main() throws {
        let item = MerchandiseItem(id: "piece", name: "Test piece", price: 40, description: "", imageURLs: [],
            available: true, variants: [
                MerchandiseVariant(id: "m-black", size: "M", color: "Black", sku: "M-BLACK", price: 42),
                MerchandiseVariant(id: "m-blue", size: "M", color: "Blue", price: 43, availableForSale: false),
                MerchandiseVariant(id: "l-blue", size: "L", color: "Blue", price: 44),
            ])
        let selection = MerchCartSelection(size: "M", color: " Black ", quantity: 1)
        let first = try MerchCartAddition.prepare(items: [], item: item, selection: selection).get()
        precondition(first.count == 1 && first[0].catalogVariantId == "m-black")
        precondition(first[0].unitPrice == 42 && first[0].sku == "M-BLACK" && first[0].color == "Black")
        let priorID = first[0].id

        let preview = try MerchandiseVariantResolver.resolveVariant(for: item, size: "M", color: "Blue",
            requiresAvailability: false)
        precondition(preview.id == "m-blue")
        for choice in [MerchCartSelection(size: "M", color: "Blue", quantity: 1),
                       MerchCartSelection(size: "L", color: "Black", quantity: 1)] {
            precondition(isFailure(MerchCartAddition.prepare(items: first, item: item, selection: choice)))
        }
        precondition(first[0].id == priorID && first[0].quantity == 1)
        let maximum = try MerchCartAddition.prepare(items: [], item: item,
            selection: .init(size: "M", color: "Black", quantity: 10)).get()
        precondition(failure(MerchCartAddition.prepare(items: maximum, item: item, selection: selection)) == .quantityLimit)
        precondition(maximum[0].quantity == 10)
        precondition(failure(MerchCartAddition.prepare(items: Array(repeating: first[0], count: 100), item: item,
            selection: .init(size: "L", color: "Blue", quantity: 1))) == .capacityLimit)
        for unavailable in [copy(item, available: false), copy(item, forSale: false), copy(item, archived: true)] {
            precondition(failure(MerchCartAddition.prepare(items: first, item: unavailable, selection: selection)) == .unavailable)
        }
        for invalidPrice in [0.0, Double.nan] {
            var invalid = item
            invalid.variants[0].price = invalidPrice
            precondition(failure(MerchCartAddition.prepare(items: first, item: invalid, selection: selection)) == .unavailable)
        }
        var changedCurrency = item
        changedCurrency.variants[0].currency = "USD"
        precondition(failure(MerchCartAddition.prepare(items: first, item: changedCurrency, selection: selection)) == .unavailable)

        let persistence = AdditionMemoryPersistence()
        let store = CheckoutResumeStore(persistence: persistence,
            verification: FirebaseCheckoutResumeVerification(), requestRecovery: FirebaseCheckoutRequestRecovery())
        _ = store.activate(uid: "A")
        try store.commitCartAddition(first, expectedUID: "A")
        precondition(persistence.records["A"]?.cart.count == 1 && persistence.saves == 1)
        let next = try MerchCartAddition.prepare(items: first, item: item,
            selection: .init(size: "L", color: "Blue", quantity: 1)).get()
        persistence.failSave = true
        do { try store.commitCartAddition(next, expectedUID: "A"); preconditionFailure("Failed save was acknowledged") }
        catch is CheckoutResumeFailure {}
        precondition(persistence.records["A"]?.cart.count == 1 && persistence.saves == 1)
        precondition(first[0].id == priorID && first.count == 1)
        persistence.failSave = false
        try store.commitCartAddition(next, expectedUID: "A")
        precondition(persistence.records["A"]?.cart.count == 2 && persistence.saves == 2)
        _ = store.activate(uid: "B")
        do { try store.commitCartAddition(next, expectedUID: "A"); preconditionFailure("Old account wrote") }
        catch is CheckoutResumeFailure {}
        precondition(persistence.records["B"] == nil && persistence.saves == 2)
        _ = store.activate(uid: "A")
        _ = try store.reserve(next)
        let saved = persistence.saves
        let reservedCartCount = persistence.records["A"]?.cart.count
        do { try store.commitCartAddition(first, expectedUID: "A"); preconditionFailure("Pending selection overwritten") }
        catch is CheckoutResumeFailure {}
        precondition(persistence.saves == saved && persistence.records["A"]?.cart.count == reservedCartCount)
        precondition(persistence.records["A"]?.pending?.count == 2)
        for returnsToA in [false, true] {
            let isolatedPersistence = AdditionMemoryPersistence()
            let isolatedStore = CheckoutResumeStore(persistence: isolatedPersistence,
                verification: FirebaseCheckoutResumeVerification(), requestRecovery: FirebaseCheckoutRequestRecovery())
            _ = isolatedStore.activate(uid: "A")
            try isolatedStore.commitCartAddition(first, expectedUID: "A")
            isolatedPersistence.onSave = {
                _ = isolatedStore.activate(uid: "B")
                if returnsToA { _ = isolatedStore.activate(uid: "A") }
            }
            do {
                try isolatedStore.commitCartAddition(next, expectedUID: "A")
                preconditionFailure("Reentrant account change produced an old-operation success")
            } catch CheckoutResumeFailure.account {}
            precondition(isolatedStore.uid == (returnsToA ? "A" : "B"))
            // A later write must use the current account's record, not a stale A record published after save.
            isolatedStore.saveCart([])
            let currentUID = returnsToA ? "A" : "B"
            precondition(isolatedPersistence.records[currentUID]?.ownerUID == currentUID)
            precondition(isolatedPersistence.records[currentUID]?.cart.isEmpty == true)
        }
        print("PASS: production cart policy + memory-injected resume store: exact selection, unavailable preview, no substitute, limits, publication, failed save/retry, account change and pending-checkout preservation. No real accounts, Keychain, purchases or network.")
    }

    private static func isFailure<T>(_ result: Result<T, MerchCartAddFailure>) -> Bool { failure(result) != nil }
    private static func failure<T>(_ result: Result<T, MerchCartAddFailure>) -> MerchCartAddFailure? {
        if case .failure(let error) = result { return error }
        return nil
    }
    private static func copy(_ item: MerchandiseItem, available: Bool = true,
                             forSale: Bool = true, archived: Bool = false) -> MerchandiseItem {
        var result = item
        result.available = available
        result.availableForSale = forSale
        result.isArchived = archived
        return result
    }
}
