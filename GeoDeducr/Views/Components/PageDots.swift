import SwiftUI

/// The row of dots under a paged view: one dot per page, the current page is a longer green one.
/// The cream background keeps the dots readable on the sky and on the green lawn.
struct PageDots: View {
    let count: Int     // how many pages there are
    let current: Int   // 0 = the first page

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? Color.accent : Color.surfaceLip)
                    .frame(width: index == current ? 22 : 8, height: 8)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .chunkyBackground(fill: .surfaceCard, lip: .outline, cornerRadius: 12, lineWidth: 2, lipHeight: 2)
        .animation(.spring, value: current)   // the long dot slides to the new page
        // VoiceOver reads one sentence instead of four shapes
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Page \(current + 1) of \(count)")
    }
}

#Preview {
    PageDots(count: 4, current: 1)
        .padding()
}
