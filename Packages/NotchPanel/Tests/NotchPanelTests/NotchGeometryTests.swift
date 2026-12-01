import CoreGraphics
import NotchPanel
import Testing

struct NotchGeometryTests {
    @Test func centersRectAtTopOfScreen() {
        let geometry = NotchGeometry(
            screenFrame: CGRect(x: 0, y: 0, width: 1512, height: 982),
            notchSize: CGSize(width: 185, height: 32)
        )

        let rect = geometry.topCenteredRect(size: CGSize(width: 400, height: 180))

        #expect(rect == CGRect(x: 556, y: 802, width: 400, height: 180))
    }
}
