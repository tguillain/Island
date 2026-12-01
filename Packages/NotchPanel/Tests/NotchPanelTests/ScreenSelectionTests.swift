import NotchPanel
import Testing

struct ScreenSelectionTests {
    private static let external = ScreenDescriptor(id: "EXT", name: "Studio Display", hasNotch: false)
    private static let builtIn = ScreenDescriptor(id: "MBP", name: "Built-in Retina Display", hasNotch: true)
    private static let secondExternal = ScreenDescriptor(id: "EXT2", name: "DELL U2723QE", hasNotch: false)

    @Test func automaticPrefersTheNotchedDisplay() {
        #expect(ScreenSelection.automatic.resolve(in: [Self.external, Self.builtIn]) == Self.builtIn)
    }

    @Test func automaticFallsBackToPrimaryWithoutNotch() {
        #expect(ScreenSelection.automatic.resolve(in: [Self.external, Self.secondExternal]) == Self.external)
    }

    @Test func primaryUsesTheMenuBarDisplay() {
        #expect(ScreenSelection.primary.resolve(in: [Self.external, Self.builtIn]) == Self.external)
    }

    @Test func specificDisplayWinsWhenConnected() {
        #expect(ScreenSelection.display(id: "EXT2").resolve(in: [Self.external, Self.builtIn, Self.secondExternal]) == Self.secondExternal)
    }

    @Test func disconnectedDisplayFallsBackToAutomatic() {
        #expect(ScreenSelection.display(id: "GONE").resolve(in: [Self.external, Self.builtIn]) == Self.builtIn)
    }

    @Test func resolvesNothingWithoutScreens() {
        #expect(ScreenSelection.automatic.resolve(in: []) == nil)
    }

    @Test(arguments: [ScreenSelection.automatic, .primary, .display(id: "37D8832A-2D66-02CA-B9F7-8F30A301B230")])
    func roundTripsStoredValue(selection: ScreenSelection) {
        #expect(ScreenSelection(storedValue: selection.storedValue) == selection)
    }
}
