#if DEBUG
import SwiftUI
import UIKit

extension Notification.Name {
    static let openDebugMenu = Notification.Name("openDebugMenu")
}

extension UIWindow {
    open override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if motion == .motionShake {
            NotificationCenter.default.post(name: .openDebugMenu, object: nil)
        }
        super.motionEnded(motion, with: event)
    }
}

/// DEBUG-only menu. Shake the device to open it (Simulator: Device › Shake).
struct DebugMenuView: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("ContextGuardUIKit") { ContextGuardUIKitCatalog() }
                NavigationLink("Test Bench") { TestBenchView() }
            }
            .navigationTitle("Debug")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct OpensDebugMenu: ViewModifier {
    @State private var isShown = false

    func body(content: Content) -> some View {
        content
            .onReceive(NotificationCenter.default.publisher(for: .openDebugMenu)) { _ in isShown = true }
            .sheet(isPresented: $isShown) { DebugMenuView() }
    }
}

extension View {
    /// For the app's root view.
    func opensDebugMenuOnShake() -> some View {
        modifier(OpensDebugMenu())
    }
}
#endif
