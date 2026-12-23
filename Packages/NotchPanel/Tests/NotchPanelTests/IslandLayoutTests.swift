import CoreGraphics
import NotchPanel
import Testing

struct IslandLayoutTests {
    @Test func opensAt464AroundAStandardNotch() {
        let layout = IslandLayout(notchWidth: 185)

        #expect(layout.expandedWidth == 464)
        #expect(layout.side(of: layout.expandedWidth) == 139.5)
        #expect(layout.compactWidth == 254)
        #expect(layout.meterWidth == 392)
    }

    @Test(arguments: [185.0, 200, 240, 320])
    func keepsBothSidesClearOfAWiderNotch(notchWidth: Double) {
        let layout = IslandLayout(notchWidth: notchWidth)

        #expect(layout.side(of: layout.expandedWidth) >= IslandLayout.minimumExpandedSide)
    }

    @Test func placesDetachedActivitiesAsOnTheBoards() {
        let layout = IslandLayout(notchWidth: 185)
        let island = CGRect(x: 243, y: 0, width: 254, height: 32)

        #expect(layout.detachedFrame(onLeadingSide: true, beside: island) == CGRect(x: 209, y: 3, width: 26, height: 26))
        #expect(layout.detachedFrame(onLeadingSide: false, beside: island) == CGRect(x: 505, y: 3, width: 26, height: 26))
    }
}
