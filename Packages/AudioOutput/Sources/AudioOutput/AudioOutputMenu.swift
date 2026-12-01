import SwiftUI

public struct AudioOutputMenu: View {
    private let controller: AudioOutputController

    public init(controller: AudioOutputController) {
        self.controller = controller
    }

    public var body: some View {
        Menu {
            ForEach(controller.devices) { device in
                Button {
                    controller.select(device)
                } label: {
                    if device.id == controller.currentDeviceID {
                        Label(device.name, systemImage: "checkmark")
                    } else {
                        Label(device.name, systemImage: device.symbolName)
                    }
                }
            }
        } label: {
            Image(systemName: controller.currentDevice?.symbolName ?? "speaker.wave.2")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.75))
                .frame(width: 28, height: 24)
                .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .help(controller.currentDevice.map { "Playing on \($0.name)" } ?? "Sound output")
        .accessibilityLabel("Sound output")
        .accessibilityValue(controller.currentDevice?.name ?? "")
        .onAppear(perform: controller.refresh)
    }
}
