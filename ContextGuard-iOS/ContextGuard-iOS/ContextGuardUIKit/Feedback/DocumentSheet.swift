import SwiftUI

/// Full text of a document. Shown as a sheet from Home and from the demo.
struct DocumentSheet: View {
    let model: Model
    var onDone: () -> Void = {}

    var body: some View {
        NavigationStack {
            ScrollView {
                Text(model.text)
                    .font(CTXFont.body)
                    .foregroundStyle(CTXColor.textPrimary)
                    .padding(CTXSpacing.s5)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle(model.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done", action: onDone)
                }
            }
        }
    }
}

#if DEBUG
#Preview("DocumentSheet") {
    DocumentSheet(model: .previewDocument)
}
#endif
