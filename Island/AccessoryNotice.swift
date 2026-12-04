import AccessoryBattery
import AudioOutput

struct AccessoryNotice: Equatable {
    let name: String
    let symbolName: String
    let battery: AccessoryBattery?

    init(device: AudioOutputDevice, battery: AccessoryBattery?) {
        name = device.name
        symbolName = device.symbolName
        self.battery = battery
    }

    var caseSymbolName: String {
        symbolName.hasPrefix("airpods") ? "\(symbolName).chargingcase.wireless" : "case"
    }
}
