// Isolated SDK typecheck glue only. Production uses its existing HomeCinemaPressed environment.
// No Rive API, renderer, lifecycle behavior or business state is mocked here.
import SwiftUI
private struct HomePressedCompileKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues {
    var homeCinemaPressed: Bool {
        get { self[HomePressedCompileKey.self] }
        set { self[HomePressedCompileKey.self] = newValue }
    }
}
