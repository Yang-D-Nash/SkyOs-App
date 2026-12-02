import Foundation

@MainActor func policyCases(_ cases: LocalCases) async {
    await cases.run("default build is sealed before any bundle/SDK operation", group: "policy") {
        try expect(!SandboxPolicy.compiledForPurchase)
        try expectFailure { _ = try SandboxPolicy.authorize() }
    }
    let formatter = ISO8601DateFormatter()
    let validExpiry = formatter.string(from: fixtureNow.addingTimeInterval(3600))
    let id = fixtureContext().runID.uuidString
    await cases.run("pure approval parser accepts bounded valid fixture only", group: "policy") {
        let c = try SandboxPolicy.validateAuthorization(bundleID: SandboxPolicy.bundleID, runID: id,
            expiry: validExpiry, buyer: "YES", now: fixtureNow)
        try expect(c.runID == fixtureContext().runID && c.accountToken == fixtureContext().accountToken)
    }
    let invalid: [(String, String?, String?, String?, String?)] = [
        ("foreign bundle", "com.invalid.app", id, validExpiry, "YES"),
        ("missing bundle", nil, id, validExpiry, "YES"),
        ("missing run", SandboxPolicy.bundleID, nil, validExpiry, "YES"),
        ("invalid run", SandboxPolicy.bundleID, "not-a-uuid", validExpiry, "YES"),
        ("missing expiry", SandboxPolicy.bundleID, id, nil, "YES"),
        ("invalid expiry", SandboxPolicy.bundleID, id, "tomorrow", "YES"),
        ("expired", SandboxPolicy.bundleID, id, formatter.string(from: fixtureNow), "YES"),
        ("beyond 24 hours", SandboxPolicy.bundleID, id, formatter.string(from: fixtureNow.addingTimeInterval(86401)), "YES"),
        ("buyer not confirmed", SandboxPolicy.bundleID, id, validExpiry, "NO"),
        ("buyer string not exact", SandboxPolicy.bundleID, id, validExpiry, "true")
    ]
    for (name, bundle, run, expiry, buyer) in invalid {
        await cases.run("rejects " + name, group: "policy") {
            try expectFailure { _ = try SandboxPolicy.validateAuthorization(bundleID: bundle, runID: run, expiry: expiry, buyer: buyer, now: fixtureNow) }
        }
    }
    await cases.run("account token deterministic and version five", group: "policy") {
        let a = fixtureContext().accountToken.uuidString.lowercased()
        try expect(a == SandboxPolicy.accountToken(for: fixtureContext().accountID).uuidString.lowercased())
        try expect(Array(a)[14] == "5" && "89ab".contains(Array(a)[19]))
        try expect(SandboxPolicy.accountToken(for: "other-owned-fixture") != fixtureContext().accountToken)
    }
    let mutations: [(String, (inout CapturedReceipt) -> Void)] = [
        ("wrong schema", { $0.schemaVersion = 2 }), ("wrong purpose", { $0.purpose = "other" }),
        ("other run", { $0.runID = UUID() }), ("other local account", { $0.localAccountID = "other" }),
        ("other account token", { $0.appAccountToken = UUID() }), ("production", { $0.environment = "Production" }),
        ("xcode simulation", { $0.environment = "Xcode" }), ("foreign bundle", { $0.bundleID = "com.other.app" }),
        ("foreign product", { $0.productID = "other" }), ("empty transaction", { $0.transactionID = "" }),
        ("zero transaction", { $0.transactionID = "0" }), ("overflow transaction", { $0.transactionID = String(repeating: "9", count: 30) }),
        ("noncanonical original", { $0.originalTransactionID = "0001" }), ("empty proof", { $0.signedTransaction = "" }),
        ("oversized proof", { $0.signedTransaction = String(repeating: "x", count: 16385) }),
        ("multibyte proof limit", { $0.signedTransaction = String(repeating: "🚀", count: 4097) }),
        ("proof newline", { $0.signedTransaction += "\n" }), ("proof control character", { $0.signedTransaction += "\u{0000}" })
    ]
    for (name, mutate) in mutations {
        await cases.run("receipt rejects " + name, group: "policy") {
            var value = syntheticReceipt(); mutate(&value)
            try expectFailure { try value.validate(context: fixtureContext()) }
        }
    }
}
