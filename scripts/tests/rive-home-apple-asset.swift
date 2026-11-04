// Real pinned macOS Rive SDK: native file/data-binding compatibility only; no UI or app installation.
import Foundation
import RiveRuntime

@main struct RiveHomeAppleAssetCheck {
    @MainActor static func main() async throws {
        guard CommandLine.arguments.count == 2 else { fatalError("Provide the local original .riv asset") }
        let data = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
        let worker = try await Worker()
        let file = try await File(source: .data(data), worker: worker)
        let artboards = try await file.getArtboardNames()
        let models = try await file.getViewModelNames()
        let assets = try await file.getAssets()
        precondition(artboards == ["SkydownLightWorld"] && models == ["LightWorldState"] && assets.isEmpty)
        let artboard = try await file.createArtboard("SkydownLightWorld")
        let instance = try await file.createViewModelInstance(.name("Default", from: .name("LightWorldState")))
        let machine = try await artboard.createStateMachine("LightWorld", binding: instance)
        for flags in 0..<8 {
            for (index, path) in ["pressed", "lightTheme", "active"].enumerated() {
                let property = BoolProperty(path: path), value = flags & (1 << index) != 0
                instance.setValue(of: property, to: value)
                let loaded = try await instance.value(of: property)
                precondition(loaded == value, "Native binding failed: \(path)")
            }
            machine.advance(by: 0.4)
        }
        print("Apple Rive SDK 6.29.0: original asset decoded, named artboard/VM/SM and 8 native binding combinations passed. Not iOS/Android native rendering or performance acceptance.")
    }
}
