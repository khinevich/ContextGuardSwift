import Foundation

extension StepProgress {
    /// Data shown by a `StepProgress`. Display data only.
    struct Model: Equatable {
        /// Starts at 1.
        var current: Int
        var total: Int
    }
}

#if DEBUG
extension StepProgress.Model {
    static let previewStart = Self(current: 1, total: 5)
    static let previewMiddle = Self(current: 3, total: 5)
}
#endif
