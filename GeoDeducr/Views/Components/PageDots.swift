import SwiftUI

/// A row of dots: one per page (or clue), the current one is a longer green dot
/// (Figma component "Clue Progress"; also used under the onboarding pages).
struct PageDots: View {
    let count: Int     // how many pages there are
    let current: Int   // 0 = the first page
    /// What one dot stands for, for VoiceOver: "Page 2 of 4" or "Clue 3 of 5".
    var itemName = "Page"

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<count, id: \.self) { index in
                Capsule()
                    .fill(index == current ? Color.accent : Color.surfaceLip)
                    .frame(width: index == current ? 22 : 8, height: 8)
            }
        }
        .animation(.spring, value: current)   // the long dot slides to the new page
        // VoiceOver reads one sentence instead of several shapes
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(itemName) \(current + 1) of \(count)")
    }
}

#Preview {
    PageDots(count: 4, current: 1)
        .padding()
}
