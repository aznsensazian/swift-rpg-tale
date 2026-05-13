import SwiftUI

/// The five hero archetypes drawn from the cover party. Each job class has its
/// own stat bias, a small ability/spell list, and a signature accent color used
/// throughout the UI and battle sprites.
enum JobClass: String, CaseIterable, Identifiable, Codable {
    case ranger      = "Ranger"
    case knight      = "Knight"
    case darkKnight  = "Dark Knight"
    case blackMage   = "Black Mage"
    case whiteMage   = "White Mage"

    var id: String { rawValue }

    var description: String {
        switch self {
        case .ranger:
            return "Viera scout. Strikes from afar with arrows of wind, poison, and starfire."
        case .knight:
            return "Sword and shield. Iron oath defends the party and breaks armor."
        case .darkKnight:
            return "Channels his own blood into the void blade to deal devastating dark damage."
        case .blackMage:
            return "Master of elemental ruin: fire, blizzard, thunder, and the falling sky."
        case .whiteMage:
            return "Healer of the crystal light. Mends wounds, lifts curses, and smites with holy."
        }
    }

    /// Base stats at level 1.
    var baseStats: Stats {
        switch self {
        case .ranger:     return Stats(maxHP: 110, maxMP: 28,  attack: 18, defense: 10, magic:  8, spirit: 10, speed: 18, luck: 14)
        case .knight:     return Stats(maxHP: 150, maxMP: 18,  attack: 17, defense: 18, magic:  6, spirit: 12, speed:  9, luck:  8)
        case .darkKnight: return Stats(maxHP: 140, maxMP: 30,  attack: 22, defense: 13, magic: 12, spirit:  6, speed: 12, luck:  6)
        case .blackMage:  return Stats(maxHP:  90, maxMP: 60,  attack:  7, defense:  7, magic: 22, spirit: 10, speed: 11, luck: 10)
        case .whiteMage:  return Stats(maxHP: 100, maxMP: 55,  attack:  9, defense:  9, magic: 14, spirit: 22, speed: 12, luck: 12)
        }
    }

    /// Per-level stat growth.
    var growth: Stats {
        switch self {
        case .ranger:     return Stats(maxHP: 14, maxMP: 4,  attack: 3, defense: 2, magic: 1, spirit: 2, speed: 2, luck: 2)
        case .knight:     return Stats(maxHP: 22, maxMP: 2,  attack: 3, defense: 4, magic: 1, spirit: 2, speed: 1, luck: 1)
        case .darkKnight: return Stats(maxHP: 18, maxMP: 4,  attack: 4, defense: 3, magic: 2, spirit: 1, speed: 2, luck: 1)
        case .blackMage:  return Stats(maxHP: 10, maxMP: 9,  attack: 1, defense: 1, magic: 4, spirit: 2, speed: 2, luck: 2)
        case .whiteMage:  return Stats(maxHP: 12, maxMP: 8,  attack: 1, defense: 2, magic: 2, spirit: 4, speed: 2, luck: 2)
        }
    }

    var accent: Color {
        switch self {
        case .ranger:     return Color(red: 0.95, green: 0.55, blue: 0.40)
        case .knight:     return Color(red: 0.78, green: 0.85, blue: 0.95)
        case .darkKnight: return Color(red: 0.74, green: 0.18, blue: 0.22)
        case .blackMage:  return Color(red: 0.66, green: 0.40, blue: 0.95)
        case .whiteMage:  return Color(red: 1.00, green: 0.95, blue: 0.78)
        }
    }

    var secondary: Color {
        switch self {
        case .ranger:     return Color(red: 0.30, green: 0.16, blue: 0.10)
        case .knight:     return Color(red: 0.35, green: 0.42, blue: 0.55)
        case .darkKnight: return Color(red: 0.10, green: 0.07, blue: 0.16)
        case .blackMage:  return Color(red: 0.16, green: 0.10, blue: 0.28)
        case .whiteMage:  return Color(red: 0.78, green: 0.66, blue: 0.50)
        }
    }

    /// The signature command verb shown on the action button.
    var attackVerb: String {
        switch self {
        case .ranger:     return "Shoot"
        case .knight:     return "Strike"
        case .darkKnight: return "Cleave"
        case .blackMage:  return "Smite"
        case .whiteMage:  return "Strike"
        }
    }
}

struct Stats: Codable, Equatable {
    var maxHP: Int
    var maxMP: Int
    var attack: Int
    var defense: Int
    var magic: Int
    var spirit: Int
    var speed: Int
    var luck: Int

    static func + (lhs: Stats, rhs: Stats) -> Stats {
        Stats(
            maxHP: lhs.maxHP + rhs.maxHP,
            maxMP: lhs.maxMP + rhs.maxMP,
            attack: lhs.attack + rhs.attack,
            defense: lhs.defense + rhs.defense,
            magic: lhs.magic + rhs.magic,
            spirit: lhs.spirit + rhs.spirit,
            speed: lhs.speed + rhs.speed,
            luck: lhs.luck + rhs.luck
        )
    }
}
