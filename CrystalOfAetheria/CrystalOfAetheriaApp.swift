import SwiftUI

@main
struct CrystalOfAetheriaApp: App {
    @StateObject private var gameState = GameState()
    @StateObject private var audio = AudioEngine.shared

    init() {
        UIApplication.shared.isIdleTimerDisabled = true
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(gameState)
                .environmentObject(audio)
                .preferredColorScheme(.dark)
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
        }
    }
}
