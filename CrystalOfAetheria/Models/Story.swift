import Foundation

enum StoryChapter: Hashable {
    case prologue
    case afterChapter1
    case afterChapter2
    case afterChapter3
    case ending

    var title: String {
        switch self {
        case .prologue:       return "PROLOGUE — The Shattered Crystal"
        case .afterChapter1:  return "CHAPTER II — The Iron Wastes"
        case .afterChapter2:  return "CHAPTER III — The Hollow Frost"
        case .afterChapter3:  return "CHAPTER IV — Where Sky Becomes Stone"
        case .ending:         return "EPILOGUE — Dawn over Aetheria"
        }
    }

    /// Paragraphs displayed one at a time.
    var lines: [String] {
        switch self {
        case .prologue:
            return [
                "Long ago, the world of Aetheria was lit by a single Crystal — a chord of pure light suspended above the cloudsea.",
                "When the Crystal sang, the seasons turned. When it sang, the dead slept. When it sang, the gates that bound the Void Below stayed shut.",
                "Then, in the year of the Hollow Moon, the Crystal shattered. A new star — black, weeping smoke — rose where its song had been.",
                "From the wound stepped MORTIS, Lord of the Void, whose hand had once pulled the Crystal apart.",
                "Five strangers, each summoned by a fragment of the broken Crystal, now stand upon the Cliffs of Verdwood and look upon a kingdom going slowly dark…",
                "— Lyra the Verdwood Ranger, her bow strung with starlight.",
                "— Cedric the Iron Oath, sword raised in a knight's vow.",
                "— Ardyn the Black Wake, whose blade drinks shadow.",
                "— Vivienne, the witch who studied the spells the gods forbade.",
                "— Eldrin, last Lightkeeper, healer to the dying.",
                "The story of the Crystal of Aetheria begins now."
            ]
        case .afterChapter1:
            return [
                "Garmoth, plague-chieftain of the Verdwood, lies broken at the heroes' feet.",
                "But his last breath whispers: \"The Iron Wastes… the Tyrant wakes…\"",
                "The party crosses the dust-fields east of the wood, where rusted soldiers walk without souls and the sky tastes of iron.",
                "Somewhere beneath the ruins of an old empire, a great hammer begins to ring."
            ]
        case .afterChapter2:
            return [
                "Magnus the Iron Tyrant falls with a sound like a mountain breaking.",
                "Eldrin kneels among the rubble and lifts a small shard of bright blue stone — the second fragment of the Crystal.",
                "Three remain. The next sings from the north, beyond the Hollow Frost — a sea of glass where Lyrith the Frost Queen reigns in silence.",
                "The party climbs into mountains that have forgotten the sun."
            ]
        case .afterChapter3:
            return [
                "Lyrith's crown rolls across the ice and shatters.",
                "Above the heroes, the sky tears open. A road of black stone rises out of the cloudsea — the path to the Crystal Tower.",
                "Mortis is waiting.",
                "There will be no return until the song is restored.",
                "Ardyn looks at each of his companions in turn, and grips the void blade. \"Then we end it,\" he says. \"All of it.\""
            ]
        case .ending:
            return [
                "Mortis falls.",
                "The shards lift from the heroes' hands and weave themselves whole again, and the Crystal sings — softly at first, then with the great clear chord that turns the seasons.",
                "Light pours back over Aetheria.",
                "Eldrin kneels in the new grass and weeps without shame. Vivienne stares at her hands as if she has never seen them. Cedric sheathes his sword.",
                "Lyra looks east, toward home, then west, toward the horizon. \"There will be other stories,\" she says.",
                "Ardyn smiles for the first time in a thousand pages.",
                "— Fin —",
                "Thank you for playing CRYSTAL OF AETHERIA."
            ]
        }
    }
}

/// A scripted encounter on the world map.
struct Encounter: Identifiable {
    let id = UUID()
    let title: String
    let region: WorldRegion
    let enemies: [EnemyArchetype]
    let isBoss: Bool
    let scalingTier: Int    // 0..3 — increases enemy stats
    let nextChapter: StoryChapter?  // Set on boss encounters
}

enum WorldRegion: String {
    case verdwood    = "Verdwood Cliffs"
    case ironWastes  = "Iron Wastes"
    case hollowFrost = "Hollow Frost"
    case crystalTower = "Crystal Tower"
}

enum EncounterLibrary {

    static let chapter1: [Encounter] = [
        Encounter(title: "Wolves on the Cliffs",
                  region: .verdwood,
                  enemies: [.shadeWolf, .shadeWolf],
                  isBoss: false, scalingTier: 0, nextChapter: nil),
        Encounter(title: "Goblin Ambush",
                  region: .verdwood,
                  enemies: [.forestGoblin, .forestGoblin, .sporeCrawler],
                  isBoss: false, scalingTier: 0, nextChapter: nil),
        Encounter(title: "Bandit Toll",
                  region: .verdwood,
                  enemies: [.banditScout, .banditScout],
                  isBoss: false, scalingTier: 1, nextChapter: nil),
        Encounter(title: "Deep Verdwood",
                  region: .verdwood,
                  enemies: [.sporeCrawler, .shadeWolf, .forestGoblin],
                  isBoss: false, scalingTier: 1, nextChapter: nil),
        Encounter(title: "GARMOTH'S DEN",
                  region: .verdwood,
                  enemies: [.bossGarmoth],
                  isBoss: true, scalingTier: 0, nextChapter: .afterChapter1),
    ]

    static let chapter2: [Encounter] = [
        Encounter(title: "Ironwalkers",
                  region: .ironWastes,
                  enemies: [.ironHusk, .ironHusk],
                  isBoss: false, scalingTier: 1, nextChapter: nil),
        Encounter(title: "Wraith-Touched Ruins",
                  region: .ironWastes,
                  enemies: [.wraith, .wraith, .ashHound],
                  isBoss: false, scalingTier: 1, nextChapter: nil),
        Encounter(title: "Ash Pack",
                  region: .ironWastes,
                  enemies: [.ashHound, .ashHound],
                  isBoss: false, scalingTier: 2, nextChapter: nil),
        Encounter(title: "Forge of Forgotten Kings",
                  region: .ironWastes,
                  enemies: [.ironHusk, .ashHound, .wraith],
                  isBoss: false, scalingTier: 2, nextChapter: nil),
        Encounter(title: "MAGNUS, THE IRON TYRANT",
                  region: .ironWastes,
                  enemies: [.bossMagnus],
                  isBoss: true, scalingTier: 0, nextChapter: .afterChapter2),
    ]

    static let chapter3: [Encounter] = [
        Encounter(title: "Frostbound Sentries",
                  region: .hollowFrost,
                  enemies: [.frostBound, .frostBound],
                  isBoss: false, scalingTier: 2, nextChapter: nil),
        Encounter(title: "Imps of the Glass Sea",
                  region: .hollowFrost,
                  enemies: [.voidImp, .voidImp, .voidImp],
                  isBoss: false, scalingTier: 2, nextChapter: nil),
        Encounter(title: "Glacial Drake",
                  region: .hollowFrost,
                  enemies: [.glacialDrake],
                  isBoss: false, scalingTier: 3, nextChapter: nil),
        Encounter(title: "Heart of the Hollow Frost",
                  region: .hollowFrost,
                  enemies: [.frostBound, .voidImp, .glacialDrake],
                  isBoss: false, scalingTier: 3, nextChapter: nil),
        Encounter(title: "LYRITH, THE FROST QUEEN",
                  region: .hollowFrost,
                  enemies: [.bossLyrith],
                  isBoss: true, scalingTier: 0, nextChapter: .afterChapter3),
    ]

    static let chapter4: [Encounter] = [
        Encounter(title: "Sentinels of the Tower",
                  region: .crystalTower,
                  enemies: [.voidSentinel, .voidSentinel],
                  isBoss: false, scalingTier: 3, nextChapter: nil),
        Encounter(title: "Lich's Choir",
                  region: .crystalTower,
                  enemies: [.crystalLich, .voidImp, .voidImp],
                  isBoss: false, scalingTier: 3, nextChapter: nil),
        Encounter(title: "Inner Sanctum",
                  region: .crystalTower,
                  enemies: [.voidSentinel, .crystalLich],
                  isBoss: false, scalingTier: 3, nextChapter: nil),
        Encounter(title: "MORTIS, LORD OF THE VOID",
                  region: .crystalTower,
                  enemies: [.bossMortis],
                  isBoss: true, scalingTier: 0, nextChapter: .ending),
    ]

    static let allChapters: [[Encounter]] = [chapter1, chapter2, chapter3, chapter4]
}
