import CoreGraphics
import Testing
@testable import NotchPanel

struct PointerHoldTests {
    private let tall = CGRect(x: 0, y: 0, width: 400, height: 200)
    private let short = CGRect(x: 0, y: 100, width: 400, height: 100)

    @Test func keepsTheIslandOpenUnderAStillPointerAfterItShrinks() {
        var hold = PointerHold()
        hold.hold(tall, pointer: CGPoint(x: 200, y: 50))

        let answer1 = hold.state(at: CGPoint(x: 200, y: 50), drawn: [short]).isInside
        #expect(answer1)
        let answer2 = hold.state(at: CGPoint(x: 210, y: 40), drawn: [short]).isInside
        #expect(answer2)
    }

    @Test func letsGoWhenThePointerLeavesTheFormerArea() {
        var hold = PointerHold()
        hold.hold(tall, pointer: CGPoint(x: 200, y: 50))

        let answer3 = hold.state(at: CGPoint(x: 200, y: -20), drawn: [short]).isInside
        #expect(!answer3)
        let answer4 = hold.state(at: CGPoint(x: 200, y: 50), drawn: [short]).isInside
        #expect(!answer4)
    }

    @Test func forgetsTheFormerAreaOnceThePointerReachesTheIsland() {
        var hold = PointerHold()
        hold.hold(tall, pointer: CGPoint(x: 200, y: 50))

        let answer5 = hold.state(at: CGPoint(x: 200, y: 150), drawn: [short]).isInside
        #expect(answer5)
        let answer6 = hold.state(at: CGPoint(x: 200, y: 50), drawn: [short]).isInside
        #expect(!answer6)
    }

    @Test func leavesTheGapBetweenShapesAlone() {
        var hold = PointerHold()
        let shapes = [CGRect(x: 0, y: 0, width: 100, height: 32), CGRect(x: 108, y: 3, width: 26, height: 26)]

        let answer7 = hold.state(at: CGPoint(x: 120, y: 16), drawn: shapes).isInside
        #expect(answer7)
        let answer8 = hold.state(at: CGPoint(x: 104, y: 16), drawn: shapes).isInside
        #expect(!answer8)
    }

    @Test func keepsTakingTheMouseUnderAStillPointerSoThatSwipingGoesOn() {
        var hold = PointerHold()
        hold.hold(tall, pointer: CGPoint(x: 200, y: 50))

        let state = hold.state(at: CGPoint(x: 204, y: 53), drawn: [short])
        #expect(state == PointerState(isInside: true, takesMouse: true))
    }

    @Test func leavesTheFreedAreaToWhatIsUnderItOnceThePointerMoves() {
        var hold = PointerHold()
        hold.hold(tall, pointer: CGPoint(x: 200, y: 50))

        let moved = hold.state(at: CGPoint(x: 260, y: 50), drawn: [short])
        #expect(moved == PointerState(isInside: true, takesMouse: false))
        let back = hold.state(at: CGPoint(x: 200, y: 50), drawn: [short])
        #expect(!back.takesMouse)
        let onIsland = hold.state(at: CGPoint(x: 200, y: 150), drawn: [short])
        #expect(onIsland == PointerState(isInside: true, takesMouse: true))
    }

    @Test func tellsAClickOnTheFreedAreaFromOneElsewhere() {
        var hold = PointerHold()
        hold.hold(tall, pointer: CGPoint(x: 200, y: 50))

        #expect(hold.isOnFreedArea(CGPoint(x: 200, y: 50), drawn: [short]))
        #expect(!hold.isOnFreedArea(CGPoint(x: 200, y: 150), drawn: [short]))
        #expect(!hold.isOnFreedArea(CGPoint(x: 500, y: 50), drawn: [short]))
        hold.release()
        #expect(!hold.isOnFreedArea(CGPoint(x: 200, y: 50), drawn: [short]))
    }
}
