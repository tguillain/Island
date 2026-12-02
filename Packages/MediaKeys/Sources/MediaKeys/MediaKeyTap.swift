import AppKit
import CoreGraphics

@MainActor
public final class MediaKeyTap {
    private nonisolated static let systemDefinedType = CGEventType(rawValue: UInt32(NSEvent.EventType.systemDefined.rawValue))!
    private nonisolated static let auxiliaryKeySubtype: Int16 = 8

    private let handler: (MediaKeyPress) -> Bool
    private var tap: CFMachPort?
    private var source: CFRunLoopSource?

    public init(handler: @escaping (MediaKeyPress) -> Bool) {
        self.handler = handler
    }

    public var isRunning: Bool {
        tap != nil
    }

    @discardableResult
    public func start() -> Bool {
        guard tap == nil else {
            return true
        }
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(1) << Self.systemDefinedType.rawValue,
            callback: mediaKeyTapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        ) else {
            return false
        }
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        self.tap = tap
        self.source = source
        return true
    }

    public func stop() {
        if let tap {
            CGEvent.tapEnable(tap: tap, enable: false)
            CFMachPortInvalidate(tap)
        }
        if let source {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), source, .commonModes)
        }
        tap = nil
        source = nil
    }

    fileprivate func reenable() {
        if let tap {
            CGEvent.tapEnable(tap: tap, enable: true)
        }
    }

    fileprivate func consumes(_ press: MediaKeyPress) -> Bool {
        handler(press)
    }

    fileprivate nonisolated static func press(from event: CGEvent) -> MediaKeyPress? {
        guard event.type == systemDefinedType,
              let nsEvent = NSEvent(cgEvent: event),
              nsEvent.subtype.rawValue == auxiliaryKeySubtype else {
            return nil
        }
        let isFineStep = event.flags.contains(.maskAlternate) && event.flags.contains(.maskShift)
        return MediaKeyPress(data1: nsEvent.data1, isFineStep: isFineStep)
    }
}

private func mediaKeyTapCallback(
    proxy: CGEventTapProxy,
    type: CGEventType,
    event: CGEvent,
    userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    guard let userInfo else {
        return Unmanaged.passUnretained(event)
    }
    let tap = Unmanaged<MediaKeyTap>.fromOpaque(userInfo).takeUnretainedValue()
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        MainActor.assumeIsolated { tap.reenable() }
        return Unmanaged.passUnretained(event)
    }
    guard let press = MediaKeyTap.press(from: event) else {
        return Unmanaged.passUnretained(event)
    }
    let consumed = MainActor.assumeIsolated { tap.consumes(press) }
    return consumed ? nil : Unmanaged.passUnretained(event)
}
