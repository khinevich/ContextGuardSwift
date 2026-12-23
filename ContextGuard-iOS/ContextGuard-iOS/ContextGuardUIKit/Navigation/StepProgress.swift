import SwiftUI

/// One bar per step, filled up to the current one. Top of the demo.
struct StepProgress: View {
    let model: Model

    var body: some View {
        VStack(spacing: CTXSpacing.s2) {
            HStack(spacing: CTXSpacing.s1) {
                ForEach(1...model.total, id: \.self) { step in
                    Capsule()
                        .fill(step <= model.current ? CTXColor.accent : CTXColor.pageDetail.opacity(CTXOpacity.border))
                        .frame(height: CTXSize.stepBar)
                }
            }
            Text("Step \(model.current) of \(model.total)")
                .font(CTXFont.caption2)
                .foregroundStyle(CTXColor.textSecondary)
        }
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
#Preview("StepProgress") {
    VStack(spacing: CTXSpacing.s6) {
        StepProgress(model: .previewStart)
        StepProgress(model: .previewMiddle)
    }
    .padding(CTXSpacing.s5)
}
#endif
