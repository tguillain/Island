import AppleMusic
import AudioOutput
import IslandUI
import SwiftUI

struct SoundOutputMenu: View {
    let audioOutput: AudioOutputController
    let player: AppleMusicPlayer

    var body: some View {
        Menu {
            Section("This Mac") {
                ForEach(audioOutput.devices) { device in
                    Button {
                        audioOutput.select(device)
                        player.playOnThisMac()
                    } label: {
                        menuLabel(device.name, symbol: device.symbolName, isChecked: isMacOutputActive && device.id == audioOutput.currentDeviceID)
                    }
                }
            }
            if !player.remoteAirPlayDevices.isEmpty {
                Section("AirPlay") {
                    ForEach(player.remoteAirPlayDevices) { device in
                        Button {
                            player.toggleAirPlay(device)
                        } label: {
                            menuLabel(device.name, symbol: device.symbolName, isChecked: device.isSelected)
                        }
                        .disabled(!device.isAvailable)
                    }
                }
            }
        } label: {
            Image(systemName: labelSymbol)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(IslandTheme.primary)
                .frame(width: 32, height: 32)
                .contentShape(Rectangle())
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .menuIndicator(.hidden)
        .fixedSize()
        .help(helpText)
        .accessibilityLabel("Sound output")
        .accessibilityValue(helpText)
        .onAppear {
            audioOutput.refresh()
            player.refreshAirPlayDevices()
        }
    }

    private var isMacOutputActive: Bool {
        player.selectedRemoteAirPlayDevices.isEmpty || player.airPlayDevices.contains { $0.isComputer && $0.isSelected }
    }

    private var labelSymbol: String {
        let remote = player.selectedRemoteAirPlayDevices
        if remote.count == 1, !isMacOutputActive {
            return remote[0].symbolName
        }
        if !remote.isEmpty {
            return "airplayaudio"
        }
        return audioOutput.currentDevice?.symbolName ?? "speaker.wave.2"
    }

    private var helpText: String {
        var names = player.selectedRemoteAirPlayDevices.map(\.name)
        if isMacOutputActive, let mac = audioOutput.currentDevice?.name {
            names.insert(mac, at: 0)
        }
        return names.isEmpty ? "Sound output" : "Playing on " + names.joined(separator: ", ")
    }

    @ViewBuilder
    private func menuLabel(_ title: String, symbol: String, isChecked: Bool) -> some View {
        if isChecked {
            Label(title, systemImage: "checkmark")
        } else {
            Label(title, systemImage: symbol)
        }
    }
}
