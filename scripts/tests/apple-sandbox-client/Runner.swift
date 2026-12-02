import Foundation

@main struct SandboxLocalTestRunner {
    @MainActor static func main() async throws {
        guard CommandLine.arguments.count == 2 else { throw LocalTestFailure(reason: "temporary fixture path required") }
        let root = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true).standardizedFileURL
        guard root.path.hasPrefix("/Volumes/SkyOS-Workspace/IDE/AppleSandboxClient-LocalTests."),
              root.lastPathComponent == "Fixtures", root.isFileURL
        else { throw LocalTestFailure(reason: "temporary SSD fixture scope required") }
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: false, attributes: [.posixPermissions: 0o700])
        let cases = LocalCases()
        await policyCases(cases); await workflowCases(cases); await persistenceCases(cases, root: root)
        let report: [String: Any] = ["passed": cases.passed, "failed": cases.failures.count, "groups": cases.groups,
            "failedCases": cases.failures, "fixtureType": "synthetic only; no real Apple signatures",
            "realStorekitCalls": 0, "realKeychainCalls": 0, "applicationStarts": 0, "installations": 0,
            "cloudWrites": 0, "realPurchases": 0, "iosDataProtectionProven": false]
        let data = try JSONSerialization.data(withJSONObject: report, options: [.prettyPrinted, .sortedKeys])
        try data.write(to: root.deletingLastPathComponent().appendingPathComponent("summary.json"), options: .withoutOverwriting)
        print(String(decoding: data, as: UTF8.self))
        if !cases.failures.isEmpty { throw LocalTestFailure(reason: "local test failures; redacted names above") }
    }
}
