enum AppUpdatePolicy {
    static func requiresUpdate(installed: String, minimum: String, storeAvailable: String) -> Bool {
        guard let installed = build(installed), let minimum = build(minimum),
              let storeAvailable = build(storeAvailable), storeAvailable >= minimum else { return false }
        return installed < minimum
    }

    private static func build(_ raw: String) -> Int32? {
        guard !raw.isEmpty, raw.utf8.count <= 10,
              raw.utf8.allSatisfy({ (48...57).contains($0) }),
              let value = Int32(raw), value > 0 else { return nil }
        return value
    }
}
