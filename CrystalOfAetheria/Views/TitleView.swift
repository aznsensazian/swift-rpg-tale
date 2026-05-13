import SwiftUI

struct TitleView: View {
    @EnvironmentObject var game: GameState
    @EnvironmentObject var audio: AudioEngine

    @State private var titleY: CGFloat = 20
    @State private var pulse: CGFloat = 1
    @State private var showPress: Bool = false

    var body: some View {
        ZStack {
            StarFieldView()

            // Distant Crystal Tower silhouette
            GeometryReader { proxy in
                Path { p in
                    let w = proxy.size.width
                    let h = proxy.size.height
                    p.move(to: CGPoint(x: w * 0.45, y: h * 0.95))
                    p.addLine(to: CGPoint(x: w * 0.55, y: h * 0.95))
                    p.addLine(to: CGPoint(x: w * 0.52, y: h * 0.35))
                    p.addLine(to: CGPoint(x: w * 0.50, y: h * 0.25))
                    p.addLine(to: CGPoint(x: w * 0.48, y: h * 0.35))
                    p.closeSubpath()
                }
                .fill(LinearGradient(colors: [Color(red: 0.55, green: 0.40, blue: 0.95).opacity(0.85),
                                              Color(red: 0.10, green: 0.05, blue: 0.30)],
                                     startPoint: .top, endPoint: .bottom))
                .shadow(color: Color(red: 0.55, green: 0.40, blue: 0.95).opacity(0.7), radius: 24)
            }
            .ignoresSafeArea()

            VStack(spacing: 18) {
                Spacer()

                Text("CRYSTAL")
                    .font(.system(size: 56, weight: .heavy, design: .serif))
                    .kerning(8)
                    .foregroundStyle(
                        LinearGradient(colors: [Color.white, Color(red: 0.65, green: 0.85, blue: 1.0)],
                                       startPoint: .top, endPoint: .bottom))
                    .shadow(color: .cyan.opacity(0.5), radius: 16)

                Text("OF AETHERIA")
                    .font(.system(size: 30, weight: .bold, design: .serif))
                    .kerning(6)
                    .foregroundStyle(LinearGradient(colors: [Color.white, Color.purple],
                                                     startPoint: .leading, endPoint: .trailing))
                    .shadow(color: .purple.opacity(0.7), radius: 12)

                Text("a story for one hero, four allies,\nand the song at the end of the sky")
                    .font(.system(size: 13, weight: .regular, design: .serif))
                    .foregroundColor(.white.opacity(0.75))
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
                    .padding(.horizontal, 24)

                Spacer()

                VStack(spacing: 14) {
                    titleButton("⚔  NEW GAME", filled: true) {
                        AudioEngine.shared.sfx(.confirm)
                        game.newGame()
                    }
                    titleButton("♪  Music: \(audio.musicEnabled ? "ON" : "OFF")", filled: false) {
                        AudioEngine.shared.toggleMusic()
                    }
                    titleButton(audio.sfxEnabled ? "✦  SFX: ON" : "✦  SFX: OFF", filled: false) {
                        audio.sfxEnabled.toggle()
                    }
                }
                .padding(.horizontal, 40)

                Spacer().frame(height: 30)

                Text("© Aetheria Studio · written in Swift · all music and sprites generated at runtime")
                    .font(.system(size: 9, weight: .light))
                    .foregroundColor(.white.opacity(0.4))
                    .padding(.bottom, 14)
            }
            .offset(y: titleY)
            .opacity(showPress ? 1 : 0)
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.4)) {
                titleY = 0
                showPress = true
            }
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                pulse = 1.06
            }
        }
    }

    @ViewBuilder
    private func titleButton(_ label: String, filled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(label)
                .font(.system(size: 17, weight: .heavy, design: .rounded))
                .kerning(2)
                .foregroundColor(filled ? .black : .white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    Group {
                        if filled {
                            LinearGradient(colors: [Color(red: 0.95, green: 0.90, blue: 0.55),
                                                    Color(red: 0.85, green: 0.70, blue: 0.30)],
                                           startPoint: .top, endPoint: .bottom)
                        } else {
                            Color.white.opacity(0.08)
                        }
                    }
                )
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(filled ? Color.yellow.opacity(0.8) : Color.white.opacity(0.4), lineWidth: 1)
                )
                .shadow(color: filled ? .yellow.opacity(0.4) : .clear, radius: 8)
        }
        .scaleEffect(filled ? pulse : 1)
    }
}
