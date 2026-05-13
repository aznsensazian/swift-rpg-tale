import SwiftUI

struct VictoryView: View {
    @EnvironmentObject var game: GameState
    @State private var fadeIn: CGFloat = 0
    @State private var sparkle: CGFloat = 0

    var body: some View {
        ZStack {
            BackgroundView(region: game.currentChapter.first?.region ?? .verdwood)
            Color.yellow.opacity(0.15).ignoresSafeArea()
            VStack(spacing: 18) {
                Text("VICTORY!")
                    .font(.system(size: 48, weight: .heavy, design: .serif))
                    .kerning(6)
                    .foregroundStyle(LinearGradient(colors: [.white, .yellow],
                                                     startPoint: .top, endPoint: .bottom))
                    .shadow(color: .yellow, radius: 12)

                if let enc = game.currentEncounter {
                    Text("Cleared: \(enc.title)")
                        .font(.system(size: 14, weight: .regular, design: .serif))
                        .foregroundColor(.white.opacity(0.9))
                }

                Spacer().frame(height: 8)

                HStack(spacing: 6) {
                    ForEach(game.party) { hero in
                        VStack(spacing: 2) {
                            CharacterSprite(character: hero, size: 56)
                                .frame(width: 56, height: 84)
                            Text("Lv \(hero.level)")
                                .font(.system(size: 11, weight: .heavy)).foregroundColor(.white)
                        }
                    }
                }

                if let enc = game.currentEncounter, enc.isBoss {
                    Text("✨  CHAPTER CLEARED  ✨")
                        .font(.system(size: 13, weight: .heavy))
                        .foregroundColor(.yellow)
                        .shadow(color: .yellow, radius: 6)
                        .padding(.top, 4)
                }

                Spacer()

                Button(action: {
                    AudioEngine.shared.sfx(.confirm)
                    if let enc = game.currentEncounter, enc.isBoss, let next = enc.nextChapter {
                        if next == .ending {
                            game.scene = .ending
                            AudioEngine.shared.play(.endingTheme)
                        } else {
                            game.scene = .interlude(next)
                        }
                    } else {
                        game.returnToWorld()
                    }
                }) {
                    Text(game.currentEncounter?.isBoss == true ? "▶  CONTINUE" : "▶  CONTINUE EXPEDITION")
                        .font(.system(size: 15, weight: .heavy, design: .rounded))
                        .foregroundColor(.black)
                        .padding(.horizontal, 30).padding(.vertical, 12)
                        .background(LinearGradient(colors: [.yellow, .orange], startPoint: .top, endPoint: .bottom))
                        .clipShape(Capsule())
                        .shadow(color: .yellow.opacity(0.4), radius: 8)
                }
                .padding(.bottom, 40)
            }
            .opacity(fadeIn)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) { fadeIn = 1 }
            withAnimation(.easeInOut(duration: 1.2).repeatForever(autoreverses: true)) { sparkle = 1 }
            AudioEngine.shared.sfx(.victory)
        }
    }
}

struct GameOverView: View {
    @EnvironmentObject var game: GameState
    @State private var fadeIn: CGFloat = 0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 24) {
                Spacer()
                Text("THE PARTY HAS FALLEN")
                    .font(.system(size: 26, weight: .heavy, design: .serif))
                    .kerning(4)
                    .foregroundColor(.red)
                    .shadow(color: .red, radius: 8)
                Text("The Crystal weeps in silence…")
                    .font(.system(size: 14, weight: .regular, design: .serif))
                    .foregroundColor(.white.opacity(0.6))
                Spacer()
                HStack(spacing: 14) {
                    Button(action: {
                        AudioEngine.shared.sfx(.confirm)
                        // Retry the same encounter with full HP/MP
                        game.rest()
                        game.startNextEncounter()
                    }) {
                        Text("⚔  RETRY")
                            .font(.system(size: 14, weight: .heavy))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24).padding(.vertical, 10)
                            .background(Color.red.opacity(0.5))
                            .clipShape(Capsule())
                    }
                    Button(action: {
                        AudioEngine.shared.sfx(.cancel)
                        game.goToTitle()
                    }) {
                        Text("⌂  TITLE")
                            .font(.system(size: 14, weight: .heavy))
                            .foregroundColor(.white)
                            .padding(.horizontal, 24).padding(.vertical, 10)
                            .background(Color.white.opacity(0.15))
                            .clipShape(Capsule())
                    }
                }
                .padding(.bottom, 60)
            }
            .opacity(fadeIn)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.5)) { fadeIn = 1 }
            AudioEngine.shared.sfx(.defeat)
        }
    }
}

struct CreditsView: View {
    @EnvironmentObject var game: GameState
    @State private var scroll: CGFloat = 0

    var body: some View {
        ZStack {
            StarFieldView()

            VStack(spacing: 30) {
                Group {
                    Text("CRYSTAL OF AETHERIA")
                        .font(.system(size: 26, weight: .heavy, design: .serif))
                        .kerning(4)
                        .foregroundColor(.white)
                    Text("— a turn-based fantasy in Swift —")
                        .font(.system(size: 13, design: .serif))
                        .foregroundColor(.white.opacity(0.7))
                }
                .padding(.top, 60)

                creditBlock("HEROES", [
                    "Lyra — Wind of the Verdwood",
                    "Cedric — Iron Oath of Veilhold",
                    "Ardyn — Sword of the Black Wake",
                    "Vivienne — Witch of the Hollow Star",
                    "Eldrin — Lightkeeper of the Mooncalf",
                ])

                creditBlock("THE FALLEN", [
                    "Garmoth the Plague-Maw",
                    "Magnus the Iron Tyrant",
                    "Lyrith, the Frost Queen",
                    "Mortis, Lord of the Void",
                ])

                creditBlock("CRAFT", [
                    "Game design · Story · Code",
                    "Procedural chiptune synthesis",
                    "Vector sprite work",
                    "Battle systems",
                    "Built with SwiftUI + AVAudioEngine",
                ])

                creditBlock("THANK YOU", [
                    "For walking the road to the Crystal Tower.",
                    "May your story have its quiet sequel.",
                ])
                .padding(.bottom, 60)

                Button(action: {
                    AudioEngine.shared.sfx(.confirm)
                    game.goToTitle()
                }) {
                    Text("⌂  TITLE SCREEN")
                        .font(.system(size: 14, weight: .heavy))
                        .foregroundColor(.white)
                        .padding(.horizontal, 30).padding(.vertical, 12)
                        .background(Color.white.opacity(0.15))
                        .clipShape(Capsule())
                }
                .padding(.bottom, 80)
            }
            .offset(y: -scroll)
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            withAnimation(.linear(duration: 60).repeatForever(autoreverses: false)) {
                scroll = 1200
            }
        }
    }

    @ViewBuilder
    private func creditBlock(_ title: String, _ lines: [String]) -> some View {
        VStack(spacing: 6) {
            Text(title)
                .font(.system(size: 13, weight: .heavy, design: .serif))
                .kerning(3)
                .foregroundColor(.yellow)
            ForEach(lines, id: \.self) { l in
                Text(l)
                    .font(.system(size: 13, design: .serif))
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
            }
        }
    }
}
