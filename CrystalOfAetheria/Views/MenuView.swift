import SwiftUI

/// In-game menu accessible from the world map. Shows party status, items,
/// and lets the player use restorative items outside of combat.
struct MenuView: View {
    @EnvironmentObject var game: GameState
    @Binding var showing: Bool
    @State private var tab: Tab = .party

    enum Tab: String, CaseIterable { case party = "Party", items = "Items", status = "Status" }

    var body: some View {
        ZStack {
            Color.black.opacity(0.85).ignoresSafeArea()

            VStack(spacing: 14) {
                HStack {
                    Text("MENU")
                        .font(.system(size: 22, weight: .heavy, design: .serif))
                        .kerning(3)
                        .foregroundColor(.white)
                    Spacer()
                    Button(action: { AudioEngine.shared.sfx(.cancel); showing = false }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                    }
                }
                .padding(.horizontal, 18)

                HStack(spacing: 4) {
                    ForEach(Tab.allCases, id: \.self) { t in
                        Button(action: { AudioEngine.shared.sfx(.cursor); tab = t }) {
                            Text(t.rawValue)
                                .font(.system(size: 13, weight: .bold))
                                .padding(.vertical, 6)
                                .frame(maxWidth: .infinity)
                                .background(tab == t ? Color.yellow.opacity(0.3) : Color.white.opacity(0.05))
                                .foregroundColor(.white)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    }
                }
                .padding(.horizontal, 18)

                switch tab {
                case .party:  partyTab
                case .items:  itemsTab
                case .status: statusTab
                }

                Spacer()
            }
            .padding(.top, 30)
        }
        .transition(.opacity)
    }

    @ViewBuilder
    private var partyTab: some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(game.party) { hero in
                    partyCard(hero)
                }
            }
            .padding(.horizontal, 18)
        }
    }

    @ViewBuilder
    private func partyCard(_ hero: Character) -> some View {
        HStack(spacing: 10) {
            CharacterSprite(character: hero, size: 64)
                .frame(width: 64, height: 96)
            VStack(alignment: .leading, spacing: 4) {
                Text("\(hero.name) — \(hero.job.rawValue)")
                    .font(.system(size: 15, weight: .heavy))
                    .foregroundColor(hero.job.accent)
                Text(hero.title)
                    .font(.system(size: 10, weight: .regular))
                    .foregroundColor(.white.opacity(0.7))
                HpMpBar(hp: hero.hp, maxHP: hero.maxHP, mp: hero.mp, maxMP: hero.maxMP)
                HStack(spacing: 10) {
                    Text("Lv \(hero.level)")
                        .font(.system(size: 11, weight: .heavy)).foregroundColor(.white)
                    Text("EXP \(hero.exp)/\(Character.expForNext(level: hero.level))")
                        .font(.system(size: 9, weight: .regular)).foregroundColor(.white.opacity(0.7))
                    if hero.limitReady {
                        Text("LIMIT READY")
                            .font(.system(size: 9, weight: .heavy)).foregroundColor(.yellow)
                            .shadow(color: .yellow, radius: 3)
                    }
                }
            }
            Spacer()
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color.black.opacity(0.55)))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(hero.job.accent.opacity(0.6), lineWidth: 1))
    }

    @ViewBuilder
    private var itemsTab: some View {
        ScrollView {
            VStack(spacing: 6) {
                ForEach(game.inventory.stacks) { stack in
                    HStack {
                        Text(stack.kind.glyph).font(.system(size: 22))
                        VStack(alignment: .leading, spacing: 2) {
                            Text(stack.kind.displayName)
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(stack.kind.color)
                            Text(stack.kind.description)
                                .font(.system(size: 10, weight: .regular))
                                .foregroundColor(.white.opacity(0.7))
                                .lineLimit(2)
                        }
                        Spacer()
                        Text("×\(stack.count)")
                            .font(.system(size: 16, weight: .heavy))
                            .foregroundColor(.white)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                    .background(Color.black.opacity(0.5))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                if game.inventory.stacks.isEmpty {
                    Text("(Inventory empty)")
                        .font(.system(size: 12)).foregroundColor(.gray)
                        .padding(.top, 24)
                }
            }
            .padding(.horizontal, 18)
        }
    }

    @ViewBuilder
    private var statusTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                statusRow("Chapter",    "\(game.chapterIndex + 1) / 4")
                statusRow("Region",     game.currentChapter.first?.region.rawValue ?? "—")
                statusRow("Battles won", "\(game.enemiesDefeated)")
                statusRow("Inventory",  "\(game.inventory.stacks.count) item types")
                let total = Int(Date().timeIntervalSince(game.totalRunTimeStart))
                statusRow("Time played", String(format: "%02d:%02d:%02d", total/3600, (total/60)%60, total%60))
                Divider().background(Color.white.opacity(0.2))
                Text("Hint: items used during battle return after each rest only at inns — but resting from the world map fully heals the party.")
                    .font(.system(size: 11, design: .serif))
                    .foregroundColor(.white.opacity(0.7))
                    .padding(.top, 6)
            }
            .padding(.horizontal, 18)
            .padding(.top, 8)
        }
    }

    @ViewBuilder
    private func statusRow(_ k: String, _ v: String) -> some View {
        HStack {
            Text(k).font(.system(size: 12, weight: .regular)).foregroundColor(.white.opacity(0.7))
            Spacer()
            Text(v).font(.system(size: 13, weight: .heavy)).foregroundColor(.white)
        }
        .padding(.horizontal, 12).padding(.vertical, 6)
        .background(Color.black.opacity(0.4)).clipShape(RoundedRectangle(cornerRadius: 6))
    }
}
