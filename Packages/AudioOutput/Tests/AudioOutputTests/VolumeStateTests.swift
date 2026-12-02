import Testing
@testable import AudioOutput

struct VolumeStateTests {
    @Test func clampsLevel() {
        #expect(VolumeState(level: 1.4, isMuted: false).level == 1)
        #expect(VolumeState(level: -0.2, isMuted: false).level == 0)
    }

    @Test func mutedVolumeIsSilent() {
        #expect(VolumeState(level: 0.6, isMuted: true).audibleLevel == 0)
        #expect(VolumeState(level: 0.6, isMuted: false).audibleLevel == 0.6)
    }
}
