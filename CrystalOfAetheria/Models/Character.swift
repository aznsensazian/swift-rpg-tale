import SwiftUI

final class Character: ObservableObject, Identifiable {
    let id = UUID()
    let name: String
    let title: String
    let job: JobClass

    @Published var level: Int
    @Published var exp: Int
    @Published var hp: Int
    @Published var mp: Int
    @Published var stats: Stats
    @Published var abilities: [Ability]
    @Published var status: Set<StatusEffect>
    @Published var statusTurns: [StatusEffect: Int]
    @Published var limit: Int           // 0...100
    @Published var isDead: Bool = false

    /// True while this character has acted this round.
    @Published var hasActed: Bool = false

    init(name: String, title: String, job: JobClass, level: Int = 1) {
        self.name = name
        self.title = title
        self.job = job
        self.level = level
        self.exp = 0
        var s = job.baseStats
        for _ in 1..<level {
            s = s + job.growth
        }
        self.stats = s
        self.hp = s.maxHP
        self.mp = s.maxMP
        self.abilities = AbilityLibrary.roster(for: job)
        self.status = []
        self.statusTurns = [:]
        self.limit = 0
    }

    var maxHP: Int { stats.maxHP }
    var maxMP: Int { stats.maxMP }
    var hpRatio: CGFloat { CGFloat(hp) / CGFloat(max(1, maxHP)) }
    var mpRatio: CGFloat { CGFloat(mp) / CGFloat(max(1, maxMP)) }
    var limitReady: Bool { limit >= 100 }

    /// Returns the ultimate / Limit Break for the character's job.
    var limitBreak: Ability {
        switch job {
        case .ranger:     return AbilityLibrary.galeShot
        case .knight:     return AbilityLibrary.aegis
        case .darkKnight: return AbilityLibrary.soulEater
        case .blackMage:  return AbilityLibrary.ultima
        case .whiteMage:  return AbilityLibrary.bahamutsWish
        }
    }

    func take(damage: Int) {
        let amount = max(0, damage)
        hp = max(0, hp - amount)
        if hp == 0 {
            isDead = true
            status.removeAll()
            statusTurns.removeAll()
        } else {
            limit = min(100, limit + max(1, amount / 14))
        }
    }

    func heal(_ amount: Int) {
        if isDead { return }
        hp = min(maxHP, hp + amount)
    }

    func revive(percent: Double = 0.5) {
        isDead = false
        hp = max(1, Int(Double(maxHP) * percent))
    }

    func spend(mp cost: Int) {
        mp = max(0, mp - cost)
    }

    func restore(mp amount: Int) {
        mp = min(maxMP, mp + amount)
    }

    func grant(_ effect: StatusEffect, turns: Int) {
        status.insert(effect)
        statusTurns[effect] = turns
    }

    func remove(_ effect: StatusEffect) {
        status.remove(effect)
        statusTurns.removeValue(forKey: effect)
    }

    func clearNegativeStatus() {
        for effect in [StatusEffect.poison, .burn, .freeze, .shock, .doom] {
            remove(effect)
        }
    }

    func tickStatuses() -> Int {
        // Returns damage suffered from DoT effects.
        var totalDamage = 0
        for (effect, _) in statusTurns {
            switch effect {
            case .poison:
                totalDamage += max(4, maxHP / 16)
            case .burn:
                totalDamage += max(6, maxHP / 12)
            case .doom:
                if (statusTurns[.doom] ?? 0) <= 1 {
                    hp = 0
                    isDead = true
                }
            default: break
            }
        }
        if totalDamage > 0 { take(damage: totalDamage) }

        // Decrement counters
        var expired: [StatusEffect] = []
        for (effect, turns) in statusTurns {
            let next = turns - 1
            if next <= 0 { expired.append(effect) }
            else { statusTurns[effect] = next }
        }
        for e in expired { remove(e) }
        return totalDamage
    }

    func awardExp(_ value: Int) -> Bool {
        exp += value
        var leveled = false
        while exp >= Self.expForNext(level: level) {
            exp -= Self.expForNext(level: level)
            level += 1
            stats = stats + job.growth
            hp = stats.maxHP
            mp = stats.maxMP
            leveled = true
        }
        return leveled
    }

    static func expForNext(level: Int) -> Int {
        80 + level * 35
    }

    static let lyra: Character = {
        let c = Character(name: "Lyra", title: "Wind of the Verdwood", job: .ranger)
        return c
    }()

    static let cedric: Character = {
        let c = Character(name: "Cedric", title: "Iron Oath of Veilhold", job: .knight)
        return c
    }()

    static let ardyn: Character = {
        let c = Character(name: "Ardyn", title: "Sword of the Black Wake", job: .darkKnight)
        return c
    }()

    static let vivienne: Character = {
        let c = Character(name: "Vivienne", title: "Witch of the Hollow Star", job: .blackMage)
        return c
    }()

    static let eldrin: Character = {
        let c = Character(name: "Eldrin", title: "Lightkeeper of the Mooncalf", job: .whiteMage)
        return c
    }()

    static func freshParty() -> [Character] {
        [
            Character(name: "Lyra",     title: "Wind of the Verdwood",       job: .ranger),
            Character(name: "Cedric",   title: "Iron Oath of Veilhold",      job: .knight),
            Character(name: "Ardyn",    title: "Sword of the Black Wake",    job: .darkKnight),
            Character(name: "Vivienne", title: "Witch of the Hollow Star",   job: .blackMage),
            Character(name: "Eldrin",   title: "Lightkeeper of the Mooncalf",job: .whiteMage),
        ]
    }
}
