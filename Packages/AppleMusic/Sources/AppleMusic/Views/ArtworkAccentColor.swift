import SwiftUI

extension AppleMusicPlayer {
    var artworkAccentColor: Color? {
        artworkAccent.map { Color(red: $0.red, green: $0.green, blue: $0.blue) }
    }
}
