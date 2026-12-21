import SwiftUI

@main struct MyApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                #if DEBUG
                .opensDebugMenuOnShake()
                #endif
        }
    }
}
