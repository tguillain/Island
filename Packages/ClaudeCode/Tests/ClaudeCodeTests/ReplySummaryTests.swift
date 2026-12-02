import Testing
@testable import ClaudeCode

struct ReplySummaryTests {
    @Test func keepsTheFirstParagraph() {
        let reply = "Le commit est poussé sur `main`.\nTout est à jour.\n\nDétails :\n- un\n- deux"

        #expect(ReplySummary.make(from: reply) == "Le commit est poussé sur main. Tout est à jour.")
    }

    @Test func stripsMarkdown() {
        let reply = "## **Fixed** the [login bug](https://example.com/pr/1)\n"

        #expect(ReplySummary.make(from: reply) == "Fixed the login bug")
    }

    @Test func skipsLeadingCodeBlocks() {
        let reply = "```swift\nlet a = 1\n```\n\nDone, the build passes."

        #expect(ReplySummary.make(from: reply) == "Done, the build passes.")
    }

    @Test func truncatesAtAWordBoundary() {
        let reply = String(repeating: "word ", count: 60)
        let summary = ReplySummary.make(from: reply)

        #expect(summary?.hasSuffix("word…") == true)
        #expect((summary?.count ?? 0) <= ReplySummary.maximumLength + 1)
    }

    @Test func returnsNothingForEmptyReplies() {
        #expect(ReplySummary.make(from: nil) == nil)
        #expect(ReplySummary.make(from: "  \n\n ") == nil)
    }
}
