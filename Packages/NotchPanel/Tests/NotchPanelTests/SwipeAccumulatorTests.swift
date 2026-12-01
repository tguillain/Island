import CoreGraphics
import NotchPanel
import Testing

struct SwipeAccumulatorTests {
    @Test func fingersMovingLeftGoToNextPage() {
        var accumulator = SwipeAccumulator(threshold: 40)
        accumulator.beginGesture()

        #expect(accumulator.consume(fingerDeltaX: -25, deltaY: 0) == nil)
        #expect(accumulator.consume(fingerDeltaX: -20, deltaY: 0) == .next)
    }

    @Test func fingersMovingRightGoToPreviousPage() {
        var accumulator = SwipeAccumulator(threshold: 40)
        accumulator.beginGesture()

        #expect(accumulator.consume(fingerDeltaX: 50, deltaY: 2) == .previous)
    }

    @Test func firesOncePerGesture() {
        var accumulator = SwipeAccumulator(threshold: 40)
        accumulator.beginGesture()

        #expect(accumulator.consume(fingerDeltaX: -60, deltaY: 0) == .next)
        #expect(accumulator.consume(fingerDeltaX: -60, deltaY: 0) == nil)

        accumulator.beginGesture()
        #expect(accumulator.consume(fingerDeltaX: -60, deltaY: 0) == .next)
    }

    @Test func ignoresMostlyVerticalScrolling() {
        var accumulator = SwipeAccumulator(threshold: 40)
        accumulator.beginGesture()

        #expect(accumulator.consume(fingerDeltaX: -30, deltaY: 45) == nil)
        #expect(accumulator.consume(fingerDeltaX: -30, deltaY: 45) == nil)
    }
}
