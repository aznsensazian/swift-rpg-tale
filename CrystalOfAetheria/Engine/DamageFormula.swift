import Foundation

struct DamageResult {
    let amount: Int
    let critical: Bool
}

/// All damage and healing math is centralized here so the numbers feel
/// consistent across all 4 chapters. Inspired by classic FF formulas:
///   physical: ((Attack^2 / (Def+1)) * Power/40) * variance
///   magic:    ((Magic^2 / (Spirit+1)) * Power/45) * variance
enum DamageFormula {

    static func damage(source: Character, ability: Ability, target: Enemy) -> DamageResult {
        let isMagic = ability.category == .blackMagic || ability.category == .whiteMagic || ability.category == .darkArts
        var raw: Double = 0
        if isMagic {
            let m = Double(source.stats.magic)
            let s = Double(target.spirit)
            raw = (m * m) / (s + 1.0) * Double(ability.basePower) / 45.0
        } else {
            let a = Double(source.stats.attack)
            let d = Double(target.defense)
            raw = (a * a) / (d + 1.0) * Double(ability.basePower) / 40.0
        }

        // Elemental modifiers
        if target.weaknesses.contains(ability.element)  { raw *= 1.6 }
        if target.resistances.contains(ability.element) { raw *= 0.5 }

        // Crit chance: 8% baseline + (luck/200)
        let critChance = 0.08 + Double(source.stats.luck) / 200.0
        let critical = Double.random(in: 0...1) < critChance
        if critical { raw *= 1.8 }

        // Bloodlust spec
        if ability.name == "Bloodlust" {
            // bonus based on missing HP
            let missing = 1.0 - Double(source.hp) / Double(source.maxHP)
            raw *= 1.0 + missing * 1.4
        }

        // Variance
        let variance = Double.random(in: 0.92...1.08)
        raw *= variance

        // Round
        return DamageResult(amount: max(1, Int(raw)), critical: critical)
    }

    static func heal(source: Character, ability: Ability, target: Character) -> Int {
        let m = Double(source.stats.spirit) + Double(source.stats.magic) * 0.5
        let raw = (m * m) / 60.0 + Double(ability.basePower) * 1.2
        return max(1, Int(raw * Double.random(in: 0.92...1.08)))
    }

    static func enemyToHero(attackPower: Int, source: Enemy, target: Character,
                            isMagic: Bool, element: Element, isAoE: Bool, enraged: Bool) -> Int {
        var raw: Double = 0
        if isMagic {
            let m = Double(source.magic)
            let s = Double(target.stats.spirit)
            raw = (m * m) / (s + 1.0) * Double(attackPower) / 50.0
        } else {
            let a = Double(source.attack)
            let d = Double(target.stats.defense)
            raw = (a * a) / (d + 1.0) * Double(attackPower) / 45.0
        }
        if target.status.contains(.shield) { raw *= 0.55 }
        if isAoE { raw *= 0.85 }
        if enraged { raw *= 1.35 }
        raw *= Double.random(in: 0.9...1.1)
        return max(1, Int(raw))
    }
}
