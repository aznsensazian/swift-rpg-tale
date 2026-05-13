import SwiftUI

/// World map: shows the encounter list for the current chapter as a path of
/// nodes, with the next encounter highlighted. Tap to embark.
struct WorldMapView: View {
    @EnvironmentObject var game: GameState
    @State private var showMenu: Bool = false

    var body: some View {
        ZStack {
            BackgroundView(region: game.currentChapter.first?.region ?? .verdwood)

            VStack(spacing: 0) {
                header
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    .padding(.bottom, 8)

                ScrollView {
                    VStack(spacing: 12) {
                        let encounters = game.currentChapter
                        ForEach(encounters.indices, id: \.self) { i in
                            let enc = encounters[i]
                            let done = i < game.encounterIndex
                            let isNext = i == game.encounterIndex
                            encounterRow(enc, done: done, isNext: isNext)
                                .onTapGesture {
                                    if isNext {
                                        AudioEngine.shared.sfx(.confirm)
                                        if enc.isBoss { AudioEngine.shared.sfx(.bossWarning) }
                                        game.startNextEncounter()
                                    }
                                }
                                .opacity(done ? 0.4 : 1)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                }

                bottomBar
                    .padding(.horizontal, 18)
                    .padding(.bottom, 18)
            }

            if showMenu {
                MenuView(showing: $showMenu)
                    .transition(.opacity)
            }
        }
    }

    @ViewBuilder
    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("CHAPTER \(game.chapterIndex + 1)")
                    .font(.system(size: 12, weight: .heavy, design: .rounded))
                    .foregroundColor(.white.opacity(0.7))
                    .kerning(2)
                Text(game.currentChapter.first?.region.rawValue ?? "")
                    .font(.system(size: 24, weight: .heavy, design: .serif))
                    .foregroundColor(.white)
                    .shadow(color: .black, radius: 4)
            }
            Spacer()
            Button(action: {
                AudioEngine.shared.sfx(.confirm)
                showMenu = true
            }) {
                Image(systemName: "list.bullet.rectangle")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundColor(.white)
                    .padding(10)
                    .background(Color.black.opacity(0.4))
                    .clipShape(Circle())
            }
        }
    }

    @ViewBuilder
    private func encounterRow(_ enc: Encounter, done: Bool, isNext: Bool) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(done ? Color.green.opacity(0.5) : (isNext ? Color.yellow : Color.gray.opacity(0.4)))
                    .frame(width: 38, height: 38)
                Image(systemName: done ? "checkmark" : (enc.isBoss ? "crown.fill" : "shield.lefthalf.filled"))
                    .foregroundColor(.white)
            }
            .shadow(color: isNext ? .yellow.opacity(0.6) : .clear, radius: 8)

            VStack(alignment: .leading, spacing: 4) {
                Text(enc.title)
                    .font(.system(size: 15, weight: enc.isBoss ? .heavy : .bold))
                    .foregroundColor(.white)
                Text(enc.enemies.map { $0.displayName }.joined(separator: " · "))
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(.white.opacity(0.7))
            }
            Spacer()
            if isNext {
                Text("▶")
                    .font(.system(size: 18, weight: .heavy))
                    .foregroundColor(.yellow)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(enc.isBoss ? Color(red: 0.30, green: 0.10, blue: 0.10).opacity(0.85)
                                 : Color.black.opacity(0.55))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(isNext ? Color.yellow : Color.white.opacity(0.15), lineWidth: isNext ? 2 : 1)
                )
        )
    }

    @ViewBuilder
    private var bottomBar: some View {
        HStack(spacing: 10) {
            // Party portraits
            ForEach(game.party) { hero in
                VStack(spacing: 2) {
                    ZStack {
                        Circle().fill(hero.job.accent.opacity(0.3))
                            .frame(width: 38, height: 38)
                        Circle().stroke(hero.job.accent, lineWidth: 2)
                            .frame(width: 38, height: 38)
                        Text(String(hero.name.prefix(1)))
                            .font(.system(size: 16, weight: .heavy))
                            .foregroundColor(.white)
                    }
                    HpMpBar(hp: hero.hp, maxHP: hero.maxHP, mp: hero.mp, maxMP: hero.maxMP, slim: true)
                        .frame(width: 50)
                    Text("Lv \(hero.level)")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundColor(.white.opacity(0.8))
                }
                .opacity(hero.isDead ? 0.45 : 1)
            }
            Spacer()
            Button(action: {
                AudioEngine.shared.sfx(.confirm)
                game.rest()
            }) {
                VStack {
                    Image(systemName: "bed.double.fill").foregroundColor(.white)
                    Text("REST")
                        .font(.system(size: 9, weight: .heavy))
                        .foregroundColor(.white)
                }
                .frame(width: 50, height: 50)
                .background(Color(red: 0.20, green: 0.50, blue: 0.30))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }
}

/// Tiny HP/MP bar for portrait or in-battle.
struct HpMpBar: View {
    let hp: Int
    let maxHP: Int
    let mp: Int
    let maxMP: Int
    var slim: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            ZStack(alignment: .leading) {
                Capsule().fill(Color.black.opacity(0.6))
                    .frame(height: slim ? 4 : 8)
                Capsule().fill(LinearGradient(colors: [Color.red, Color.orange],
                                              startPoint: .leading, endPoint: .trailing))
                    .frame(width: barWidth(value: hp, max: maxHP), height: slim ? 4 : 8)
            }
            if maxMP > 0 {
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.black.opacity(0.6))
                        .frame(height: slim ? 3 : 5)
                    Capsule().fill(LinearGradient(colors: [Color.blue, Color.cyan],
                                                  startPoint: .leading, endPoint: .trailing))
                        .frame(width: barWidth(value: mp, max: maxMP), height: slim ? 3 : 5)
                }
            }
        }
    }

    private func barWidth(value: Int, max: Int) -> CGFloat {
        let frac = CGFloat(value) / CGFloat(Swift.max(1, max))
        return (slim ? 50 : 120) * frac
    }
}
