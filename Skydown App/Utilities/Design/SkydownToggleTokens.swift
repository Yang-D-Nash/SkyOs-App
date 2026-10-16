import SwiftUI

struct SkydownToggleTokens {
    var inset: CGFloat { SkydownLayout.stackSpacingRelaxed }
    var spacing: CGFloat { SkydownLayout.stackSpacingCompact }
    var radius: CGFloat { SkydownLayout.messageBubbleRadius }
    var minimumHeight: CGFloat { SkydownLayout.minimumTouchTarget }
    var titleFont: Font { .headline }
    var subtitleFont: Font { .footnote }
    var trackWidth: CGFloat { 50 }
    var trackHeight: CGFloat { 30 }
    var thumbSize: CGFloat { 24 }
    var thumbInset: CGFloat { SkydownLayout.microTickRadius }
    var disabledOpacity: Double { 0.6 }
}
