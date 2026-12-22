//
//  ContextSize.swift
//  ContextGuard
//

import FoundationModels

/// How many tokens the on-device model reads at once: 4,096 on iOS 26, reported by the system on iOS 27.
enum ContextSize {

    /// Right after the app starts, the system can report 0, so this asks again for up to two seconds.
    /// - Returns: `nil` if the size stays unknown.
    static func current(
        read: () -> Int = { SystemLanguageModel.default.contextSize },
        retryDelay: Duration = .milliseconds(100)
    ) async -> Int? {
        for _ in 0..<20 {
            let size = read()
            if size > 0 { return size }
            do { try await Task.sleep(for: retryDelay) } catch { return nil }
        }
        return nil
    }
}
