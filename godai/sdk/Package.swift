// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "GodaiSDK",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [.library(name: "GodaiSDK", targets: ["GodaiSDK"])],
    targets: [
        .target(name: "CGodai", path: ".",
                exclude: ["release", "Tests", "android", "apple", "examples", "research", "checks", "src/gguf.cpp"],
                sources: ["src/session.cpp", "src/tools.cpp", "src/resolve.cpp", "mobile/bridge.cpp", "mobile/models.cpp"],
                publicHeadersPath: "mobile/include",
                cxxSettings: [.headerSearchPath("include"), .headerSearchPath("vendor"), .headerSearchPath("vendor/rules")]),
        .target(name: "GodaiSDK", dependencies: ["CGodai"], path: "apple"),
        .testTarget(name: "GodaiSDKTests", dependencies: ["GodaiSDK"])
    ],
    cxxLanguageStandard: .cxx17
)
