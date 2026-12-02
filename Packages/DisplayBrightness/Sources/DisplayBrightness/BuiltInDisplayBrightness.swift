import CoreGraphics
import Foundation

@MainActor
public final class BuiltInDisplayBrightness {
    private typealias GetBrightness = @convention(c) (CGDirectDisplayID, UnsafeMutablePointer<Float>) -> Int32
    private typealias SetBrightness = @convention(c) (CGDirectDisplayID, Float) -> Int32

    private static let frameworkPath = "/System/Library/PrivateFrameworks/DisplayServices.framework/DisplayServices"
    private static let maxDisplays: UInt32 = 16

    private let getBrightness: GetBrightness
    private let setBrightness: SetBrightness

    public init?() {
        guard let handle = dlopen(Self.frameworkPath, RTLD_LAZY),
              let getter = dlsym(handle, "DisplayServicesGetBrightness"),
              let setter = dlsym(handle, "DisplayServicesSetBrightness") else {
            return nil
        }
        getBrightness = unsafeBitCast(getter, to: GetBrightness.self)
        setBrightness = unsafeBitCast(setter, to: SetBrightness.self)
    }

    public var level: Double? {
        guard let display = Self.builtInDisplay() else {
            return nil
        }
        var value = Float(0)
        return getBrightness(display, &value) == 0 ? Double(value) : nil
    }

    @discardableResult
    public func setLevel(_ level: Double) -> Double? {
        guard let display = Self.builtInDisplay(),
              setBrightness(display, Float(BrightnessLevel.clamped(level))) == 0 else {
            return nil
        }
        return self.level
    }

    private static func builtInDisplay() -> CGDirectDisplayID? {
        var displays = [CGDirectDisplayID](repeating: 0, count: Int(maxDisplays))
        var count: UInt32 = 0
        guard CGGetOnlineDisplayList(maxDisplays, &displays, &count) == .success else {
            return nil
        }
        return displays.prefix(Int(count)).first { CGDisplayIsBuiltin($0) != 0 && CGDisplayIsActive($0) != 0 }
    }
}
