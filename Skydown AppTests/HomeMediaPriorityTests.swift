import Testing
@testable import Skydown_App

struct HomeMediaPriorityTests {
    @Test func availableContentWinsOverTimeOfDay() {
        #expect(HomeMediaPriority.choose(hasTrack: false, hasVideo: true, hour: 8) == .video)
        #expect(HomeMediaPriority.choose(hasTrack: true, hasVideo: false, hour: 20) == .music)
    }

    @Test func clockOnlyBreaksTiesAndEmptyStateIsDeterministic() {
        #expect(HomeMediaPriority.choose(hasTrack: true, hasVideo: true, hour: 11) == .music)
        #expect(HomeMediaPriority.choose(hasTrack: true, hasVideo: true, hour: 12) == .video)
        #expect(HomeMediaPriority.choose(hasTrack: false, hasVideo: false, hour: 20) == .music)
    }
}
