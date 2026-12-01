import Testing
@testable import NotchPanel

struct FileDragTrackerTests {
    @Test func beginsWhenAPressStartsAFileDrag() {
        var tracker = FileDragTracker()
        tracker.mouseWentDown(changeCount: 10)

        #expect(tracker.update(isPressed: true, changeCount: 10, hasFiles: true) == nil)
        #expect(tracker.update(isPressed: true, changeCount: 11, hasFiles: true) == .began)
        #expect(tracker.update(isPressed: true, changeCount: 11, hasFiles: true) == nil)
        #expect(tracker.update(isPressed: false, changeCount: 11, hasFiles: true) == .ended)
    }

    @Test func ignoresStaleDragPasteboardFromAnEarlierDrag() {
        var tracker = FileDragTracker()
        tracker.mouseWentDown(changeCount: 11)

        #expect(tracker.update(isPressed: true, changeCount: 11, hasFiles: true) == nil)
        #expect(tracker.update(isPressed: false, changeCount: 11, hasFiles: true) == nil)
    }

    @Test func ignoresDragsWithoutFiles() {
        var tracker = FileDragTracker()
        tracker.mouseWentDown(changeCount: 3)

        #expect(tracker.update(isPressed: true, changeCount: 4, hasFiles: false) == nil)
        #expect(!tracker.isDragging)
    }
}
