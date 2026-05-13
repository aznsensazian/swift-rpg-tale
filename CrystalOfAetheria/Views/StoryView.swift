import SwiftUI

struct StoryView: View {
    @EnvironmentObject var game: GameState
    let chapter: StoryChapter

    @State private var lineIndex: Int = 0
    @State private var charsShown: Int = 0
    @State private var fadeIn: CGFloat = 0
    private let typeSpeed: Double = 0.022

    private var lines: [String] { chapter.lines }

    var body: some View {
        ZStack {
            // Backdrop differs per chapter
            backdrop

            VStack(spacing: 22) {
                Text(chapter.title)
                    .font(.system(size: 22, weight: .heavy, design: .serif))
                    .kerning(3)
                    .foregroundColor(.white.opacity(0.95))
                    .multilineTextAlignment(.center)
                    .padding(.top, 30)

                Spacer()

                Text(visibleLine)
                    .font(.system(size: 18, weight: .regular, design: .serif))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .lineSpacing(6)
                    .padding(.horizontal, 28)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .opacity(fadeIn)

                Spacer()

                Button(action: advance) {
                    Text(isFinalLine ? (chapter == .ending ? "▶  END" : "▶  Continue")
                                     : (charsShown == lines[lineIndex].count ? "▶  Tap to continue" : "▶  Skip text"))
                        .font(.system(size: 14, weight: .heavy, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 26)
                        .padding(.vertical, 10)
                        .background(Color.white.opacity(0.1))
                        .clipShape(Capsule())
                        .overlay(Capsule().stroke(Color.white.opacity(0.4), lineWidth: 1))
                }
                .padding(.bottom, 36)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.7)) { fadeIn = 1 }
            startTyping()
        }
        .contentShape(Rectangle())
        .onTapGesture { advance() }
    }

    private var visibleLine: String {
        guard lineIndex < lines.count else { return "" }
        let line = lines[lineIndex]
        let idx = line.index(line.startIndex, offsetBy: min(charsShown, line.count))
        return String(line[..<idx])
    }

    private var isFinalLine: Bool { lineIndex >= lines.count - 1 && charsShown == (lines.last?.count ?? 0) }

    @ViewBuilder
    private var backdrop: some View {
        switch chapter {
        case .prologue, .ending:
            StarFieldView()
        case .afterChapter1:
            BackgroundView(region: .ironWastes).overlay(Color.black.opacity(0.5))
        case .afterChapter2:
            BackgroundView(region: .hollowFrost).overlay(Color.black.opacity(0.5))
        case .afterChapter3:
            BackgroundView(region: .crystalTower).overlay(Color.black.opacity(0.5))
        }
    }

    private func startTyping() {
        guard lineIndex < lines.count else { return }
        charsShown = 0
        let total = lines[lineIndex].count
        for c in 0...total {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(c) * typeSpeed) {
                if lineIndex < lines.count && c <= lines[lineIndex].count {
                    charsShown = c
                    if c % 4 == 0 { AudioEngine.shared.sfx(.cursor) }
                }
            }
        }
    }

    private func advance() {
        AudioEngine.shared.sfx(.confirm)
        if lineIndex >= lines.count { exitChapter(); return }
        let line = lines[lineIndex]
        if charsShown < line.count {
            charsShown = line.count
            return
        }
        if lineIndex + 1 < lines.count {
            lineIndex += 1
            startTyping()
        } else {
            exitChapter()
        }
    }

    private func exitChapter() {
        switch chapter {
        case .prologue:
            game.continueAfterPrologue()
        case .afterChapter1, .afterChapter2, .afterChapter3:
            game.advanceToNextChapter()
        case .ending:
            withAnimation { game.scene = .credits }
            AudioEngine.shared.play(.endingTheme)
        }
    }
}
