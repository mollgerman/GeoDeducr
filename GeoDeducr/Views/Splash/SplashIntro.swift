import Foundation

/// The values the splash's start animation changes over time (one KeyframeTrack each).
/// Lecture W3, slide 11: native iOS animation with SwiftUI's KeyframeAnimator.
/// https://developer.apple.com/documentation/swiftui/keyframeanimator
struct SplashIntro {
    /// The size of the globe: 1 is its normal size.
    var globeScale: Double
    /// How far below its place the logo is, in points.
    var logoOffset: Double
    /// 0 = the logo is invisible, 1 = fully visible.
    var logoOpacity: Double

    /// Before the animation: a tiny globe and the logo hidden below its place.
    static let start = SplashIntro(globeScale: 0.2, logoOffset: 60, logoOpacity: 0)

    /// After the animation: everything at its normal size and place.
    /// People with Reduce Motion turned on see this from the first frame.
    static let end = SplashIntro(globeScale: 1, logoOffset: 0, logoOpacity: 1)
}
