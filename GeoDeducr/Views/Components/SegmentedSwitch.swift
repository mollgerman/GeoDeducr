import SwiftUI

/// The design system's segmented control: two or more options side by side, one of them chosen.
/// It does the job of SwiftUI's segmented Picker (HIG, Segmented controls: "a linear set of two or
/// more segments… each segment functions as a button") with the app's chunky look.
/// Every segment is a real Button, so VoiceOver reads it as a button and says which one is selected.
struct SegmentedSwitch<Value: Hashable>: View {
    /// What the switch chooses, e.g. "Show as". VoiceOver reads it before the segments.
    let title: String
    /// The options in the order they appear, e.g. [.stamps, .list].
    let options: [Value]
    /// The text of a segment, e.g. { $0.rawValue }.
    let label: (Value) -> String
    /// The chosen option. The view that owns it (@State or @AppStorage) passes it with $.
    @Binding var selection: Value

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Side by side; at the accessibility text sizes one under the other, so every label fits
    /// in full (HIG, Typography: let text grow, don't truncate it). AnyLayout switches between
    /// the two stacks without rebuilding the buttons.
    private var layout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(spacing: 4))
            : AnyLayout(HStackLayout(spacing: 4))
    }

    var body: some View {
        layout {
            ForEach(options, id: \.self) { option in
                segment(for: option)
            }
        }
        .padding(4)
        .chunkyBackground(fill: .surfaceLip, lip: .outline, cornerRadius: 16, lineWidth: 2.5, lipHeight: 3)
        // One group for VoiceOver: "Show as", then the segments inside it.
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }

    private func segment(for option: Value) -> some View {
        let isSelected = option == selection
        return Button {
            // Reduce Motion: the chosen segment changes at once instead of fading (HIG, Motion).
            withAnimation(reduceMotion ? nil : .snappy) {
                selection = option
            }
        } label: {
            Text(label(option))
                .font(.gdHeadline)
                .foregroundStyle(isSelected ? Color.textOnBoard : Color.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: 40)   // equal widths (HIG); 40 + 4 + 4 padding = 48 pt tall
                .background {
                    if isSelected {
                        // The chosen segment is a small wooden button, like the Home board.
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.surfaceBoard)
                            .stroke(Color.outline, lineWidth: 2)
                    }
                }
                .contentShape(.rect)   // the whole segment reacts to a tap, not only its text
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var usesMiles = false
    SegmentedSwitch(title: "Distance", options: [false, true],
                    label: { $0 ? "Miles" : "Kilometres" }, selection: $usesMiles)
        .padding()
        .background(Color.skyBottom)
}
