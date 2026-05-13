import SwiftUI

enum EnemyArchetype: String, Codable {
    // Forest / road
    case shadeWolf
    case forestGoblin
    case sporeCrawler
    case banditScout
    // Ruins
    case ironHusk
    case wraith
    case ashHound
    // Ice cavern
    case glacialDrake
    case frostBound
    case voidImp
    // Void / final
    case crystalLich
    case voidSentinel
    // Bosses (escalating)
    case bossGarmoth       // chapter 1 boss — forest plague chieftain
    case bossMagnus        // chapter 2 boss — iron tyrant golem
    case bossLyrith        // chapter 3 boss — frost queen wyrm
    case bossMortis        // FINAL — void lord

    var isBoss: Bool {
        switch self {
        case .bossGarmoth, .bossMagnus, .bossLyrith, .bossMortis: return true
        default: return false
        }
    }

    var displayName: String {
        switch self {
        case .shadeWolf:     return "Shade Wolf"
        case .forestGoblin:  return "Goblin Brigand"
        case .sporeCrawler:  return "Spore Crawler"
        case .banditScout:   return "Bandit Scout"
        case .ironHusk:      return "Iron Husk"
        case .wraith:        return "Wraith"
        case .ashHound:      return "Ash Hound"
        case .glacialDrake:  return "Glacial Drake"
        case .frostBound:    return "Frost-Bound"
        case .voidImp:       return "Void Imp"
        case .crystalLich:   return "Crystal Lich"
        case .voidSentinel:  return "Void Sentinel"
        case .bossGarmoth:   return "Garmoth the Plague-Maw"
        case .bossMagnus:    return "Magnus the Iron Tyrant"
        case .bossLyrith:    return "Lyrith, the Frost Queen"
        case .bossMortis:    return "Mortis, Lord of the Void"
        }
    }
}

final class Enemy: ObservableObject, Identifiable {
    let id = UUID()
    let archetype: EnemyArchetype
    let displayName: String

    @Published var hp: Int
    @Published var maxHP: Int
    @Published var attack: Int
    @Published var defense: Int
    @Published var magic: Int
    @Published var spirit: Int
    @Published var speed: Int
    let expReward: Int
    let weaknesses: Set<Element>
    let resistances: Set<Element>
    let aiPattern: [AIAction]

    @Published var status: Set<StatusEffect> = []
    @Published var statusTurns: [StatusEffect: Int] = [:]
    @Published var isDead: Bool = false

    /// Used to flash the sprite when struck.
    @Published var flashing: Bool = false

    init(archetype: EnemyArchetype,
         hp: Int, attack: Int, defense: Int, magic: Int, spirit: Int, speed: Int,
         expReward: Int,
         weaknesses: Set<Element> = [],
         resistances: Set<Element> = [],
         aiPattern: [AIAction]) {
        self.archetype = archetype
        self.displayName = archetype.displayName
        self.hp = hp
        self.maxHP = hp
        self.attack = attack
        self.defense = defense
        self.magic = magic
        self.spirit = spirit
        self.speed = speed
        self.expReward = expReward
        self.weaknesses = weaknesses
        self.resistances = resistances
        self.aiPattern = aiPattern
    }

    var hpRatio: CGFloat { CGFloat(hp) / CGFloat(max(1, maxHP)) }

    func take(damage: Int) {
        let amount = max(0, damage)
        hp = max(0, hp - amount)
        if hp == 0 { isDead = true }
    }

    func grant(_ effect: StatusEffect, turns: Int) {
        status.insert(effect)
        statusTurns[effect] = turns
    }

    func tickStatuses() -> Int {
        var total = 0
        for (effect, _) in statusTurns {
            switch effect {
            case .poison: total += max(4, maxHP / 16)
            case .burn:   total += max(6, maxHP / 12)
            default: break
            }
        }
        if total > 0 { take(damage: total) }
        var expired: [StatusEffect] = []
        for (effect, turns) in statusTurns {
            let next = turns - 1
            if next <= 0 { expired.append(effect) }
            else { statusTurns[effect] = next }
        }
        for e in expired {
            status.remove(e)
            statusTurns.removeValue(forKey: e)
        }
        return total
    }
}

/// Pre-rolled AI moves chosen each turn from the enemy's pattern.
enum AIAction: Codable, Hashable {
    case basicAttack(power: Int, name: String)
    case heavyAttack(power: Int, name: String)
    case aoeAttack(power: Int, name: String, element: Element)
    case statusStrike(power: Int, name: String, status: StatusEffect, chance: Double)
    case heal(power: Int, name: String)
    case enrage // boss: increase damage scaling
}

// MARK: - Enemy Factory

enum EnemyFactory {

    static func make(_ a: EnemyArchetype, scaling: Int = 0) -> Enemy {
        let s = scaling
        switch a {
        // ─── Forest / Chapter 1 ─────────────────────────────────────
        case .shadeWolf:
            return Enemy(archetype: a,
                hp: 70 + 8 * s, attack: 18 + 2*s, defense: 5, magic: 0, spirit: 4, speed: 14,
                expReward: 16 + 3*s,
                weaknesses: [.fire, .holy], resistances: [.dark],
                aiPattern: [
                    .basicAttack(power: 18, name: "Bite"),
                    .basicAttack(power: 18, name: "Claw"),
                    .heavyAttack(power: 26, name: "Lunge"),
                ])

        case .forestGoblin:
            return Enemy(archetype: a,
                hp: 60 + 6*s, attack: 14 + 2*s, defense: 7, magic: 0, spirit: 4, speed: 10,
                expReward: 14 + 3*s,
                weaknesses: [.fire], resistances: [],
                aiPattern: [
                    .basicAttack(power: 14, name: "Cleaver Hack"),
                    .statusStrike(power: 12, name: "Rusty Stab", status: .poison, chance: 0.40),
                ])

        case .sporeCrawler:
            return Enemy(archetype: a,
                hp: 55 + 5*s, attack: 10 + s, defense: 4, magic: 12, spirit: 6, speed: 7,
                expReward: 18 + 3*s,
                weaknesses: [.fire, .ice], resistances: [.poison],
                aiPattern: [
                    .statusStrike(power: 8,  name: "Spore Cloud", status: .poison, chance: 0.65),
                    .basicAttack(power: 12, name: "Pincers"),
                ])

        case .banditScout:
            return Enemy(archetype: a,
                hp: 80 + 8*s, attack: 19 + 2*s, defense: 8, magic: 2, spirit: 4, speed: 14,
                expReward: 20 + 3*s,
                weaknesses: [.holy], resistances: [],
                aiPattern: [
                    .basicAttack(power: 18, name: "Dagger Throw"),
                    .heavyAttack(power: 28, name: "Cutpurse Lunge"),
                ])

        // ─── Ruins / Chapter 2 ──────────────────────────────────────
        case .ironHusk:
            return Enemy(archetype: a,
                hp: 140 + 12*s, attack: 22 + 2*s, defense: 16, magic: 0, spirit: 6, speed: 6,
                expReward: 28 + 4*s,
                weaknesses: [.thunder], resistances: [.physical, .poison],
                aiPattern: [
                    .basicAttack(power: 22, name: "Iron Slam"),
                    .heavyAttack(power: 34, name: "Hammerfall"),
                    .basicAttack(power: 22, name: "Iron Slam"),
                ])

        case .wraith:
            return Enemy(archetype: a,
                hp: 90 + 8*s, attack: 12 + 2*s, defense: 6, magic: 22, spirit: 12, speed: 13,
                expReward: 26 + 4*s,
                weaknesses: [.holy, .fire], resistances: [.dark, .physical],
                aiPattern: [
                    .statusStrike(power: 14, name: "Cold Touch", status: .freeze, chance: 0.35),
                    .aoeAttack(power: 16, name: "Howl of the Lost", element: .dark),
                ])

        case .ashHound:
            return Enemy(archetype: a,
                hp: 110 + 10*s, attack: 24 + 2*s, defense: 9, magic: 6, spirit: 6, speed: 16,
                expReward: 30 + 4*s,
                weaknesses: [.ice, .holy], resistances: [.fire],
                aiPattern: [
                    .basicAttack(power: 24, name: "Searing Fang"),
                    .statusStrike(power: 18, name: "Ember Breath", status: .burn, chance: 0.5),
                ])

        // ─── Ice Cavern / Chapter 3 ─────────────────────────────────
        case .glacialDrake:
            return Enemy(archetype: a,
                hp: 200 + 18*s, attack: 28 + 2*s, defense: 14, magic: 18, spirit: 14, speed: 11,
                expReward: 45 + 5*s,
                weaknesses: [.fire, .thunder], resistances: [.ice, .physical],
                aiPattern: [
                    .basicAttack(power: 28, name: "Talon Slash"),
                    .aoeAttack(power: 26, name: "Frostbreath", element: .ice),
                    .heavyAttack(power: 40, name: "Wing Buffet"),
                ])

        case .frostBound:
            return Enemy(archetype: a,
                hp: 130 + 12*s, attack: 22 + 2*s, defense: 12, magic: 12, spirit: 10, speed: 9,
                expReward: 36 + 4*s,
                weaknesses: [.fire], resistances: [.ice],
                aiPattern: [
                    .basicAttack(power: 22, name: "Crystal Strike"),
                    .statusStrike(power: 20, name: "Hoarfrost", status: .freeze, chance: 0.45),
                ])

        case .voidImp:
            return Enemy(archetype: a,
                hp: 100 + 10*s, attack: 16 + 2*s, defense: 8, magic: 24, spirit: 10, speed: 18,
                expReward: 34 + 4*s,
                weaknesses: [.holy], resistances: [.dark, .nonElement],
                aiPattern: [
                    .basicAttack(power: 18, name: "Void Claw"),
                    .aoeAttack(power: 22, name: "Black Pulse", element: .dark),
                ])

        // ─── Crystal Tower ────────────────────────────────────────
        case .crystalLich:
            return Enemy(archetype: a,
                hp: 220 + 20*s, attack: 24 + 2*s, defense: 14, magic: 30, spirit: 18, speed: 12,
                expReward: 60 + 6*s,
                weaknesses: [.holy], resistances: [.dark, .ice, .physical],
                aiPattern: [
                    .aoeAttack(power: 26, name: "Void Burst", element: .dark),
                    .heavyAttack(power: 38, name: "Crystal Shard"),
                    .heal(power: 60, name: "Reconstitute"),
                ])

        case .voidSentinel:
            return Enemy(archetype: a,
                hp: 260 + 22*s, attack: 30 + 2*s, defense: 18, magic: 20, spirit: 14, speed: 9,
                expReward: 70 + 6*s,
                weaknesses: [.thunder, .holy], resistances: [.physical, .dark],
                aiPattern: [
                    .basicAttack(power: 30, name: "Halberd Sweep"),
                    .heavyAttack(power: 44, name: "Iron Decree"),
                    .statusStrike(power: 28, name: "Doom Mark", status: .doom, chance: 0.3),
                ])

        // ─── BOSSES (escalating) ────────────────────────────────
        case .bossGarmoth:
            // Chapter 1 boss — strong attack, AoE roar
            return Enemy(archetype: a,
                hp: 520, attack: 28, defense: 12, magic: 8, spirit: 10, speed: 12,
                expReward: 220,
                weaknesses: [.fire, .holy], resistances: [.poison],
                aiPattern: [
                    .basicAttack(power: 28, name: "Plague Cleaver"),
                    .aoeAttack(power: 24, name: "Poison Mist", element: .poison),
                    .statusStrike(power: 22, name: "Foul Bite", status: .poison, chance: 0.85),
                    .heavyAttack(power: 38, name: "Tyrant Roar"),
                ])

        case .bossMagnus:
            // Chapter 2 boss — hits like a truck, defensive
            return Enemy(archetype: a,
                hp: 1050, attack: 36, defense: 22, magic: 12, spirit: 14, speed: 8,
                expReward: 500,
                weaknesses: [.thunder], resistances: [.physical, .fire, .poison],
                aiPattern: [
                    .basicAttack(power: 36, name: "Iron Crusher"),
                    .heavyAttack(power: 52, name: "Mountain Cleave"),
                    .aoeAttack(power: 30, name: "Quake", element: .nonElement),
                    .basicAttack(power: 36, name: "Iron Crusher"),
                    .enrage,
                ])

        case .bossLyrith:
            // Chapter 3 boss — fast caster
            return Enemy(archetype: a,
                hp: 1700, attack: 32, defense: 18, magic: 38, spirit: 22, speed: 18,
                expReward: 900,
                weaknesses: [.fire], resistances: [.ice, .dark],
                aiPattern: [
                    .aoeAttack(power: 34, name: "Blizzaga", element: .ice),
                    .heavyAttack(power: 50, name: "Glacial Lance"),
                    .statusStrike(power: 38, name: "Heart of Winter", status: .freeze, chance: 0.6),
                    .aoeAttack(power: 30, name: "Frozen Wind", element: .ice),
                    .basicAttack(power: 36, name: "Royal Slash"),
                    .enrage,
                ])

        case .bossMortis:
            // FINAL BOSS — apocalyptic
            return Enemy(archetype: a,
                hp: 3200, attack: 44, defense: 26, magic: 50, spirit: 30, speed: 16,
                expReward: 2400,
                weaknesses: [.holy], resistances: [.dark, .nonElement, .physical, .ice, .fire, .thunder],
                aiPattern: [
                    .aoeAttack(power: 42, name: "Void Cataclysm", element: .dark),
                    .heavyAttack(power: 60, name: "Severance"),
                    .aoeAttack(power: 36, name: "Doom Pulse", element: .dark),
                    .statusStrike(power: 44, name: "Mark of the End", status: .doom, chance: 0.5),
                    .heavyAttack(power: 72, name: "Star Render"),
                    .enrage,
                    .aoeAttack(power: 56, name: "Apocalypse", element: .dark),
                ])
        }
    }
}
