import SwiftUI

/// The black shape of the island: rounded below, and flaring into the top edge of the screen
/// like the camera housing. The flares draw outside the frame.
struct IslandShape: Shape {
    var bottomRadius: CGFloat
    var flare: CGFloat

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(bottomRadius, flare) }
        set {
            bottomRadius = newValue.first
            flare = newValue.second
        }
    }

    func path(in rect: CGRect) -> Path {
        var path = UnevenRoundedRectangle(bottomLeadingRadius: bottomRadius, bottomTrailingRadius: bottomRadius, style: .continuous)
            .path(in: rect)
        path.move(to: CGPoint(x: rect.minX - flare, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + flare))
        path.addArc(tangent1End: CGPoint(x: rect.minX, y: rect.minY), tangent2End: CGPoint(x: rect.minX - flare, y: rect.minY), radius: flare)
        path.closeSubpath()
        path.move(to: CGPoint(x: rect.maxX + flare, y: rect.minY))
        path.addArc(tangent1End: CGPoint(x: rect.maxX, y: rect.minY), tangent2End: CGPoint(x: rect.maxX, y: rect.minY + flare), radius: flare)
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}
