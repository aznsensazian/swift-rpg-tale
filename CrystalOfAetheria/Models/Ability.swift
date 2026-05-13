import SwiftUI

enum Element: String, Codable, CaseIterable {
    case physical, fire, ice, thunder, holy, dark, wind, poison, nonElement

    var color: Color {
        switch self {
        case .physical:   return .white
        case .fire:       return Color(red: 1.00, green: 0.45, blue: 0.20)
        case .ice:        return Color(red: 0.55, green: 0.85, blue: 1.00)
        case .thunder:    return Color(red: 1.00, green: 0.95, blue: 0.45)
        case .holy:       return Color(red: 1.00, green: 0.95, blue: 0.75)
        case .dark:       return Color(red: 0.55, green: 0.30, blue: 0.85)
        case .wind:       return Color(red: 0.65, green: 0.95, blue: 0.65)
        case .poison:     return Color(red: 0.55, green: 0.85, blue: 0.30)
        case .nonElement: return Color.gray
        }
    }

    var glyph: String {
        switch self {
        case .physical:   return "✦"
        case .fire:       return "🔥"
        case .ice:        return "❄"
        case .thunder:    return "⚡"
        case .holy:       return "✶"
        case .dark:       return "✱"
        case .wind:       return "༄"
        case .poison:     return "☠"
        case .nonElement: return "◇"
        }
    }
}

enum AbilityCategory: String, Codable {
    case skill   // physical, costs MP optionally
    case blackMagic
    case whiteMagic
    case darkArts
    case limit   // overdrive — costs no MP but requires limit gauge
}

enum TargetingMode: String, Codable {
    case singleEnemy
    case allEnemies
    case singleAlly
    case allAllies
    case selfOnly
}

enum StatusEffect: String, Codable, CaseIterable {
    case poison
    case burn
    case freeze
    case shock
    case shield      // defense up
    case haste
    case reflect
    case provoke     // forces enemies to target the caster
    case doom        // turn counter to KO
}

struct Ability: Identifiable, Hashable, Codable {
    let id: UUID
    var name: String
    var category: AbilityCategory
    var element: Element
    var mpCost: Int
    var basePower: Int
    var targeting: TargetingMode
    var inflicts: StatusEffect?
    var inflictChance: Double          // 0...1
    var healing: Bool
    var description: String
    var animation: AbilityAnimation

    init(id: UUID = UUID(), name: String, category: AbilityCategory, element: Element,
         mpCost: Int, basePower: Int, targeting: TargetingMode,
         inflicts: StatusEffect? = nil, inflictChance: Double = 0.0,
         healing: Bool = false, description: String,
         animation: AbilityAnimation) {
        self.id = id
        self.name = name
        self.category = category
        self.element = element
        self.mpCost = mpCost
        self.basePower = basePower
        self.targeting = targeting
        self.inflicts = inflicts
        self.inflictChance = inflictChance
        self.healing = healing
        self.description = description
        self.animation = animation
    }
}

enum AbilityAnimation: String, Codable {
    case slash
    case pierce
    case arrowVolley
    case fireBurst
    case iceShards
    case thunderbolt
    case shadowWave
    case holyBeam
    case heal
    case windCutter
    case meteor
    case ultimaSurge
}

// MARK: - Ability library

enum AbilityLibrary {

    // Ranger: Lyra
    static let aimedShot = Ability(
        name: "Aimed Shot", category: .skill, element: .physical,
        mpCost: 4, basePower: 28, targeting: .singleEnemy,
        description: "A precise shot that lands a critical strike.",
        animation: .pierce)

    static let arrowVolley = Ability(
        name: "Arrow Volley", category: .skill, element: .physical,
        mpCost: 10, basePower: 18, targeting: .allEnemies,
        description: "Looses a fan of arrows striking every foe.",
        animation: .arrowVolley)

    static let venomShot = Ability(
        name: "Venom Shot", category: .skill, element: .poison,
        mpCost: 8, basePower: 14, targeting: .singleEnemy,
        inflicts: .poison, inflictChance: 0.85,
        description: "A toxin-coated arrow that poisons the target.",
        animation: .pierce)

    static let galeShot = Ability(
        name: "Gale Shot", category: .skill, element: .wind,
        mpCost: 14, basePower: 38, targeting: .singleEnemy,
        description: "Wind-veined arrow that pierces armor.",
        animation: .windCutter)

    // Knight: Cedric
    static let shieldBash = Ability(
        name: "Shield Bash", category: .skill, element: .physical,
        mpCost: 5, basePower: 22, targeting: .singleEnemy,
        inflicts: .shock, inflictChance: 0.35,
        description: "Slams the foe with the shield, stunning them.",
        animation: .slash)

    static let ironOath = Ability(
        name: "Iron Oath", category: .skill, element: .nonElement,
        mpCost: 8, basePower: 0, targeting: .selfOnly,
        inflicts: .provoke, inflictChance: 1.0,
        description: "Raises defense and draws enemy aggression.",
        animation: .holyBeam)

    static let lionsRoar = Ability(
        name: "Lion's Roar", category: .skill, element: .physical,
        mpCost: 12, basePower: 30, targeting: .allEnemies,
        description: "A thunderous strike against every foe.",
        animation: .slash)

    static let aegis = Ability(
        name: "Aegis", category: .skill, element: .nonElement,
        mpCost: 14, basePower: 0, targeting: .allAllies,
        inflicts: .shield, inflictChance: 1.0,
        description: "Surrounds the party with mirrored shields.",
        animation: .holyBeam)

    // Dark Knight: Ardyn
    static let darkSlash = Ability(
        name: "Dark Slash", category: .darkArts, element: .dark,
        mpCost: 6, basePower: 30, targeting: .singleEnemy,
        description: "Pours shadow into the void blade for a cleaving slash.",
        animation: .shadowWave)

    static let bloodlust = Ability(
        name: "Bloodlust", category: .darkArts, element: .dark,
        mpCost: 12, basePower: 60, targeting: .singleEnemy,
        description: "Spends a portion of HP to deal massive damage.",
        animation: .shadowWave)

    static let darkWave = Ability(
        name: "Dark Wave", category: .darkArts, element: .dark,
        mpCost: 16, basePower: 26, targeting: .allEnemies,
        description: "Releases a wave of void energy across the field.",
        animation: .shadowWave)

    static let soulEater = Ability(
        name: "Soul Eater", category: .limit, element: .dark,
        mpCost: 0, basePower: 110, targeting: .singleEnemy,
        description: "Devours the foe's essence. Limit Break.",
        animation: .ultimaSurge)

    // Black Mage: Vivienne
    static let fire = Ability(
        name: "Fire", category: .blackMagic, element: .fire,
        mpCost: 6, basePower: 26, targeting: .singleEnemy,
        inflicts: .burn, inflictChance: 0.25,
        description: "Hurls a sphere of flame.",
        animation: .fireBurst)

    static let blizzard = Ability(
        name: "Blizzard", category: .blackMagic, element: .ice,
        mpCost: 6, basePower: 26, targeting: .singleEnemy,
        inflicts: .freeze, inflictChance: 0.2,
        description: "Conjures jagged shards of ice.",
        animation: .iceShards)

    static let thunder = Ability(
        name: "Thunder", category: .blackMagic, element: .thunder,
        mpCost: 6, basePower: 26, targeting: .singleEnemy,
        inflicts: .shock, inflictChance: 0.2,
        description: "Calls down a forking bolt.",
        animation: .thunderbolt)

    static let firaga = Ability(
        name: "Firaga", category: .blackMagic, element: .fire,
        mpCost: 18, basePower: 48, targeting: .allEnemies,
        description: "A roaring inferno that immolates the field.",
        animation: .fireBurst)

    static let meteor = Ability(
        name: "Meteor", category: .blackMagic, element: .nonElement,
        mpCost: 30, basePower: 64, targeting: .allEnemies,
        description: "Drags a fragment of sky down upon the enemy.",
        animation: .meteor)

    static let ultima = Ability(
        name: "Ultima", category: .limit, element: .nonElement,
        mpCost: 0, basePower: 130, targeting: .allEnemies,
        description: "The forbidden spell. Limit Break.",
        animation: .ultimaSurge)

    // White Mage: Eldrin
    static let cure = Ability(
        name: "Cure", category: .whiteMagic, element: .holy,
        mpCost: 6, basePower: 50, targeting: .singleAlly,
        healing: true,
        description: "Mends a single ally's wounds.",
        animation: .heal)

    static let cura = Ability(
        name: "Cura", category: .whiteMagic, element: .holy,
        mpCost: 14, basePower: 110, targeting: .singleAlly,
        healing: true,
        description: "Calls a column of soft light.",
        animation: .heal)

    static let curaga = Ability(
        name: "Curaga", category: .whiteMagic, element: .holy,
        mpCost: 24, basePower: 90, targeting: .allAllies,
        healing: true,
        description: "Heals the whole party.",
        animation: .heal)

    static let esuna = Ability(
        name: "Esuna", category: .whiteMagic, element: .holy,
        mpCost: 10, basePower: 0, targeting: .singleAlly,
        description: "Lifts harmful curses from an ally.",
        animation: .heal)

    static let holy = Ability(
        name: "Holy", category: .whiteMagic, element: .holy,
        mpCost: 22, basePower: 58, targeting: .singleEnemy,
        description: "A pillar of crystal light smites the foe.",
        animation: .holyBeam)

    static let bahamutsWish = Ability(
        name: "Bahamut's Wish", category: .limit, element: .holy,
        mpCost: 0, basePower: 95, targeting: .allEnemies,
        description: "Calls upon the dragon king. Limit Break.",
        animation: .ultimaSurge)

    /// Default ability roster per job class.
    static func roster(for job: JobClass) -> [Ability] {
        switch job {
        case .ranger:     return [aimedShot, venomShot, arrowVolley, galeShot]
        case .knight:     return [shieldBash, ironOath, lionsRoar, aegis]
        case .darkKnight: return [darkSlash, bloodlust, darkWave, soulEater]
        case .blackMage:  return [fire, blizzard, thunder, firaga, meteor, ultima]
        case .whiteMage:  return [cure, cura, curaga, esuna, holy, bahamutsWish]
        }
    }
}
