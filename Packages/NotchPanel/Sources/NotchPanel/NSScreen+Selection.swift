import AppKit
import ColorSync

public extension NSScreen {
    var screenDescriptor: ScreenDescriptor? {
        guard
            let number = deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber,
            let uuid = CGDisplayCreateUUIDFromDisplayID(number.uint32Value)?.takeRetainedValue(),
            let identifier = CFUUIDCreateString(nil, uuid) as String?
        else {
            return nil
        }
        return ScreenDescriptor(id: identifier, name: localizedName, hasNotch: safeAreaInsets.top > 0)
    }

    static var screenDescriptors: [ScreenDescriptor] {
        screens.compactMap(\.screenDescriptor)
    }

    static func screen(for selection: ScreenSelection) -> NSScreen? {
        let candidates = screens.compactMap { screen in screen.screenDescriptor.map { (descriptor: $0, screen: screen) } }
        guard let chosen = selection.resolve(in: candidates.map(\.descriptor)) else {
            return main
        }
        return candidates.first { $0.descriptor == chosen }?.screen
    }
}
