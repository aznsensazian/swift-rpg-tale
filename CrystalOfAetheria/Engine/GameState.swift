import SwiftUI
import Combine

enum GameScene: Hashable {
    case title
    case prologue
    case worldMap
    case battle
    case victory
    case gameOver
    case interlude(StoryChapter)
    case ending
    case credits
}

/// The persistent state of a playthrough. Owns the party, inventory,
/// world progress, and current scene.
final class GameState: ObservableObject {

    // MARK: - Top-level state
    @Published var scene: GameScene = .title
    @Published var party: [Character] = []
    @Published var inventory: Inventory = .starter()

    // MARK: - World progress
    @Published var chapterIndex: Int = 0           // 0..3
    @Published var encounterIndex: Int = 0
    @Published var currentEncounter: Encounter?
    @Published var currentBattle: BattleEngine?

    /// Inserted whenever a new boss is reached so the menu can warn the user.
    @Published var bossWarning: String?

    // MARK: - Stats trackers
    @Published var enemiesDefeated: Int = 0
    @Published var totalRunTimeStart: Date = Date()

    var currentChapter: [Encounter] {
        guard chapterIndex >= 0 && chapterIndex < EncounterLibrary.allChapters.count else { return [] }
        return EncounterLibrary.allChapters[chapterIndex]
    }

    var nextEncounter: Encounter? {
        let list = currentChapter
        guard encounterIndex < list.count else { return nil }
        return list[encounterIndex]
    }

    var allChaptersComplete: Bool {
        chapterIndex >= EncounterLibrary.allChapters.count
    }

    // MARK: - Game lifecycle

    func newGame() {
        party = Character.freshParty()
        inventory = .starter()
        chapterIndex = 0
        encounterIndex = 0
        currentEncounter = nil
        currentBattle = nil
        bossWarning = nil
        enemiesDefeated = 0
        totalRunTimeStart = Date()
        withAnimation(.easeInOut) { scene = .prologue }
        AudioEngine.shared.play(.titleTheme)
    }

    func continueAfterPrologue() {
        withAnimation(.easeInOut) { scene = .worldMap }
        AudioEngine.shared.play(.worldTheme(region: .verdwood))
    }

    // MARK: - Encounter flow

    func startNextEncounter() {
        guard let enc = nextEncounter else {
            // Chapter cleared
            return
        }
        currentEncounter = enc
        let enemies = enc.enemies.map { EnemyFactory.make($0, scaling: enc.scalingTier) }
        let engine = BattleEngine(party: party, enemies: enemies, isBoss: enc.isBoss, encounter: enc)
        currentBattle = engine
        engine.onResolved = { [weak self] outcome in
            self?.resolve(outcome)
        }
        if enc.isBoss {
            if enc.enemies.contains(.bossMortis) {
                AudioEngine.shared.play(.finalBossTheme)
            } else {
                AudioEngine.shared.play(.bossTheme)
            }
        } else {
            AudioEngine.shared.play(.battleTheme)
        }
        withAnimation(.easeInOut) { scene = .battle }
        engine.begin()
    }

    func resolve(_ outcome: BattleOutcome) {
        switch outcome {
        case .victory(let exp):
            for c in party where !c.isDead {
                _ = c.awardExp(exp / max(1, party.filter { !$0.isDead }.count))
            }
            enemiesDefeated += currentEncounter?.enemies.count ?? 0

            // Reward small loot
            if let enc = currentEncounter {
                if enc.isBoss {
                    inventory.add(.hiPotion, count: 3)
                    inventory.add(.turbo, count: 2)
                    inventory.add(.phoenixDown, count: 2)
                    inventory.add(.elixir, count: 1)
                } else {
                    if Int.random(in: 0..<100) < 60 {
                        inventory.add(.potion)
                    }
                    if Int.random(in: 0..<100) < 30 {
                        inventory.add(.ether)
                    }
                    if Int.random(in: 0..<100) < 10 {
                        inventory.add(.phoenixDown)
                    }
                }
            }

            encounterIndex += 1
            AudioEngine.shared.play(.victoryFanfare)
            withAnimation { scene = .victory }

        case .defeat:
            AudioEngine.shared.play(.gameOverTheme)
            withAnimation { scene = .gameOver }
        }
    }

    func advanceToNextChapter() {
        chapterIndex += 1
        encounterIndex = 0
        if chapterIndex >= EncounterLibrary.allChapters.count {
            withAnimation { scene = .ending }
            AudioEngine.shared.play(.endingTheme)
        } else {
            withAnimation { scene = .worldMap }
            let region = currentChapter.first?.region ?? .verdwood
            AudioEngine.shared.play(.worldTheme(region: region))
        }
    }

    func returnToWorld() {
        currentBattle = nil
        currentEncounter = nil
        // Full party heal between random battles? FF style: no.
        if !allChaptersComplete {
            let region = currentChapter.first?.region ?? .verdwood
            AudioEngine.shared.play(.worldTheme(region: region))
        }
        withAnimation { scene = .worldMap }
    }

    func goToTitle() {
        scene = .title
        AudioEngine.shared.play(.titleTheme)
    }

    /// Inn: full heal & revive. Used on world map between fights.
    func rest() {
        for c in party {
            if c.isDead { c.revive(percent: 1.0) }
            c.hp = c.maxHP
            c.mp = c.maxMP
            c.status.removeAll()
            c.statusTurns.removeAll()
        }
    }
}
