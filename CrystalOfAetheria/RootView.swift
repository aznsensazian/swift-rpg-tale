import SwiftUI

struct RootView: View {
    @EnvironmentObject var game: GameState
    @EnvironmentObject var audio: AudioEngine

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            switch game.scene {
            case .title:
                TitleView()
                    .transition(.opacity)
            case .prologue:
                StoryView(chapter: .prologue)
                    .transition(.opacity)
            case .worldMap:
                WorldMapView()
                    .transition(.opacity)
            case .battle:
                BattleView()
                    .transition(.opacity)
            case .victory:
                VictoryView()
                    .transition(.opacity)
            case .gameOver:
                GameOverView()
                    .transition(.opacity)
            case .interlude(let chapter):
                StoryView(chapter: chapter)
                    .transition(.opacity)
            case .ending:
                StoryView(chapter: .ending)
                    .transition(.opacity)
            case .credits:
                CreditsView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.45), value: game.scene)
        .onAppear {
            audio.start()
            audio.play(.titleTheme)
        }
        .preferredColorScheme(.dark)
    }
}
