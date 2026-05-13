import SwiftUI
import Combine

enum BattleOutcome {
    case victory(expTotal: Int)
    case defeat
}

enum BattleTurnOwner: Hashable {
    case hero(UUID)
    case enemy(UUID)
}

struct BattleLogEntry: Identifiable {
    let id = UUID()
    let text: String
    let color: Color
}

/// One floating damage / heal indicator above a sprite.
final class FloatingNumber: Identifiable, ObservableObject {
    let id = UUID()
    let amount: Int
    let color: Color
    let critical: Bool
    let targetID: UUID
    init(amount: Int, color: Color, critical: Bool, targetID: UUID) {
        self.amount = amount; self.color = color; self.critical = critical; self.targetID = targetID
    }
}

/// One screen-wide overlay effect for an ability animation.
final class EffectInstance: Identifiable, ObservableObject {
    let id = UUID()
    let animation: AbilityAnimation
    let element: Element
    let targets: [UUID]
    let onAllies: Bool
    init(animation: AbilityAnimation, element: Element, targets: [UUID], onAllies: Bool) {
        self.animation = animation; self.element = element; self.targets = targets; self.onAllies = onAllies
    }
}

/// The turn-based combat engine. Drives the loop:
///   plan turn order → wait for hero input → execute action → resolve →
///   advance to next combatant → repeat until victory or defeat.
final class BattleEngine: ObservableObject {

    // MARK: - Inputs
    let party: [Character]
    let enemies: [Enemy]
    let isBoss: Bool
    let encounter: Encounter?

    // MARK: - State
    @Published var turnOrder: [BattleTurnOwner] = []
    @Published var currentTurn: Int = 0
    @Published var roundNumber: Int = 1
    @Published var log: [BattleLogEntry] = []
    @Published var floatingNumbers: [FloatingNumber] = []
    @Published var activeEffect: EffectInstance?
    @Published var awaitingInput: Bool = false
    @Published var isOver: Bool = false
    @Published var heroSelected: Character?
    @Published var screenShake: CGFloat = 0
    @Published var enragedEnemies: Set<UUID> = []

    /// True when the player is currently picking the target for an ability.
    @Published var targetingPrompt: TargetingPrompt?

    var onResolved: ((BattleOutcome) -> Void)?

    init(party: [Character], enemies: [Enemy], isBoss: Bool, encounter: Encounter? = nil) {
        self.party = party
        self.enemies = enemies
        self.isBoss = isBoss
        self.encounter = encounter
    }

    func begin() {
        for c in party { c.hasActed = false }
        announce("⚔  \(isBoss ? "BOSS BATTLE" : "BATTLE!")", color: isBoss ? .red : .yellow)
        if let enc = encounter {
            announce(enc.title, color: .white)
        }
        rollTurnOrder()
        advance()
    }

    // MARK: - Turn order

    /// Each round we pre-roll an order by speed (with a small random jitter).
    private func rollTurnOrder() {
        var entries: [(BattleTurnOwner, Int)] = []
        for c in party where !c.isDead {
            let jitter = Int.random(in: -3...3)
            let speed = c.stats.speed + (c.status.contains(.haste) ? 12 : 0)
            entries.append((.hero(c.id), speed + jitter))
        }
        for e in enemies where !e.isDead {
            let jitter = Int.random(in: -3...3)
            entries.append((.enemy(e.id), e.speed + jitter))
        }
        entries.sort { $0.1 > $1.1 }
        turnOrder = entries.map { $0.0 }
        currentTurn = 0
    }

    // MARK: - Turn loop

    func advance() {
        // Win/lose checks first
        if enemies.allSatisfy({ $0.isDead }) { finish(victory: true); return }
        if party.allSatisfy({ $0.isDead })   { finish(victory: false); return }

        if currentTurn >= turnOrder.count {
            roundNumber += 1
            for c in party {
                let dot = c.tickStatuses()
                if dot > 0 { spawnFloating(amount: dot, color: .green, critical: false, target: c.id) }
            }
            for e in enemies {
                let dot = e.tickStatuses()
                if dot > 0 { spawnFloating(amount: dot, color: .green, critical: false, target: e.id) }
            }
            // Recheck after DoT
            if enemies.allSatisfy({ $0.isDead }) { finish(victory: true); return }
            if party.allSatisfy({ $0.isDead })   { finish(victory: false); return }
            rollTurnOrder()
        }

        let owner = turnOrder[currentTurn]
        switch owner {
        case .hero(let id):
            guard let hero = party.first(where: { $0.id == id }) else { skipTurn(); return }
            if hero.isDead { skipTurn(); return }
            if hero.status.contains(.freeze) {
                announce("\(hero.name) is frozen and cannot move!", color: .cyan)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) { self.skipTurn() }
                return
            }
            heroSelected = hero
            awaitingInput = true

        case .enemy(let id):
            guard let foe = enemies.first(where: { $0.id == id }) else { skipTurn(); return }
            if foe.isDead { skipTurn(); return }
            if foe.status.contains(.freeze) {
                announce("\(foe.displayName) is frozen!", color: .cyan)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.75) { self.skipTurn() }
                return
            }
            awaitingInput = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in
                self?.executeEnemyTurn(foe)
            }
        }
    }

    private func skipTurn() {
        currentTurn += 1
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) { [weak self] in self?.advance() }
    }

    // MARK: - Player command interface

    func playerChose(ability: Ability, target: Any?) {
        guard let hero = heroSelected else { return }
        guard hero.mp >= ability.mpCost || ability.category == .limit else {
            announce("Not enough MP.", color: .gray); return
        }
        if ability.category == .limit && !hero.limitReady {
            announce("Limit Break not ready.", color: .gray); return
        }
        awaitingInput = false
        targetingPrompt = nil
        executeAbility(hero: hero, ability: ability, target: target)
    }

    func playerChoseItem(_ kind: ItemKind, target: Any?, inventory: Inventory) {
        guard let hero = heroSelected else { return }
        guard inventory.count(kind) > 0 else {
            announce("Out of \(kind.displayName).", color: .gray); return
        }
        awaitingInput = false
        targetingPrompt = nil
        applyItem(kind: kind, source: hero, target: target, inventory: inventory)
    }

    func playerDefends() {
        guard let hero = heroSelected else { return }
        hero.grant(.shield, turns: 1)
        announce("\(hero.name) braces for impact.", color: .blue)
        awaitingInput = false
        nextTurn()
    }

    func playerFlees() {
        // Only allowed in non-boss battles. 60% success.
        guard !isBoss else {
            announce("You cannot flee from this battle!", color: .red)
            return
        }
        if Int.random(in: 0..<100) < 60 {
            announce("Escaped!", color: .yellow)
            isOver = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                self.onResolved?(.victory(expTotal: 0))
            }
        } else {
            announce("Couldn't escape!", color: .gray)
            awaitingInput = false
            nextTurn()
        }
    }

    // MARK: - Ability execution

    private func executeAbility(hero: Character, ability: Ability, target: Any?) {
        // Pay costs
        if ability.category == .limit {
            hero.limit = 0
        } else {
            hero.spend(mp: ability.mpCost)
        }

        // Bloodlust pays HP
        if ability.name == "Bloodlust" {
            hero.take(damage: max(1, hero.maxHP / 8))
            spawnFloating(amount: hero.maxHP / 8, color: .red, critical: false, target: hero.id)
        }

        announce("\(hero.name) uses \(ability.name)!", color: hero.job.accent)
        AudioEngine.shared.sfx(for: ability)

        var enemyTargets: [Enemy] = []
        var allyTargets: [Character] = []

        switch ability.targeting {
        case .singleEnemy:
            if let e = target as? Enemy, !e.isDead { enemyTargets = [e] }
            else { enemyTargets = [enemies.first(where: { !$0.isDead })].compactMap { $0 } }
        case .allEnemies:
            enemyTargets = enemies.filter { !$0.isDead }
        case .singleAlly:
            if let a = target as? Character { allyTargets = [a] }
            else { allyTargets = [hero] }
        case .allAllies:
            allyTargets = party.filter { !$0.isDead }
        case .selfOnly:
            allyTargets = [hero]
        }

        // Play visual effect on appropriate side
        let onAllies = !allyTargets.isEmpty && enemyTargets.isEmpty
        let targetIDs: [UUID] = onAllies
            ? allyTargets.map { $0.id }
            : enemyTargets.map { $0.id }
        activeEffect = EffectInstance(animation: ability.animation,
                                      element: ability.element,
                                      targets: targetIDs,
                                      onAllies: onAllies)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak self] in
            self?.activeEffect = nil
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) { [weak self] in
            guard let self = self else { return }
            if ability.healing {
                for ally in allyTargets {
                    if ally.isDead { continue }
                    let amount = DamageFormula.heal(source: hero, ability: ability, target: ally)
                    ally.heal(amount)
                    self.spawnFloating(amount: amount, color: .green, critical: false, target: ally.id)
                }
            } else if ability.basePower == 0 && ability.name == "Esuna" {
                for ally in allyTargets {
                    ally.clearNegativeStatus()
                    self.announce("\(ally.name) is purified.", color: .white)
                }
            } else if ability.basePower == 0 {
                // status / buff only
                for ally in allyTargets {
                    if let e = ability.inflicts {
                        ally.grant(e, turns: 3)
                    }
                }
            } else {
                for foe in enemyTargets {
                    if foe.isDead { continue }
                    let result = DamageFormula.damage(source: hero, ability: ability, target: foe)
                    foe.take(damage: result.amount)
                    foe.flashing = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { foe.flashing = false }
                    self.spawnFloating(amount: result.amount, color: ability.element.color, critical: result.critical, target: foe.id)
                    if let inflict = ability.inflicts, Double.random(in: 0...1) < ability.inflictChance {
                        foe.grant(inflict, turns: 3)
                        self.announce("\(foe.displayName) is \(inflict.rawValue.uppercased())!", color: ability.element.color)
                    }
                }
                self.shake(intensity: ability.basePower > 50 ? 18 : 8)
            }
            self.nextTurn()
        }
    }

    // MARK: - Items

    private func applyItem(kind: ItemKind, source: Character, target: Any?, inventory: Inventory) {
        _ = inventory.consume(kind)
        announce("\(source.name) uses \(kind.displayName).", color: kind.color)
        AudioEngine.shared.sfx(.itemUse)

        switch kind {
        case .potion:
            if let a = target as? Character { a.heal(80); spawnFloating(amount: 80, color: .green, critical: false, target: a.id) }
        case .hiPotion:
            if let a = target as? Character { a.heal(250); spawnFloating(amount: 250, color: .green, critical: false, target: a.id) }
        case .xPotion:
            if let a = target as? Character { let heal = a.maxHP - a.hp; a.heal(heal); spawnFloating(amount: heal, color: .green, critical: false, target: a.id) }
        case .ether:
            if let a = target as? Character { a.restore(mp: 40); spawnFloating(amount: 40, color: .blue, critical: false, target: a.id) }
        case .turbo:
            if let a = target as? Character { a.restore(mp: 120); spawnFloating(amount: 120, color: .blue, critical: false, target: a.id) }
        case .elixir:
            if let a = target as? Character {
                let h = a.maxHP - a.hp, m = a.maxMP - a.mp
                a.heal(h); a.restore(mp: m)
                spawnFloating(amount: h, color: .green, critical: false, target: a.id)
            }
        case .phoenixDown:
            if let a = target as? Character, a.isDead { a.revive(); spawnFloating(amount: a.hp, color: .orange, critical: true, target: a.id) }
        case .antidote:
            if let a = target as? Character { a.remove(.poison); announce("\(a.name)'s poison fades.", color: .green) }
        case .remedy:
            if let a = target as? Character { a.clearNegativeStatus(); announce("\(a.name) is restored.", color: .cyan) }
        case .megaBomb:
            for e in enemies where !e.isDead {
                let dmg = 90 + Int.random(in: 0...30)
                e.take(damage: dmg)
                spawnFloating(amount: dmg, color: .red, critical: false, target: e.id)
            }
            shake(intensity: 18)
        case .grenade:
            if let e = target as? Enemy, !e.isDead {
                let dmg = 60 + Int.random(in: 0...20)
                e.take(damage: dmg)
                spawnFloating(amount: dmg, color: .red, critical: false, target: e.id)
            }
            shake(intensity: 12)
        case .potionShard:
            if let a = target as? Character { a.stats.maxHP += 5; a.hp += 5; announce("\(a.name) feels stronger.", color: .yellow) }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak self] in
            self?.nextTurn()
        }
    }

    // MARK: - Enemy AI

    private func executeEnemyTurn(_ foe: Enemy) {
        let move = pickEnemyMove(foe)

        switch move {
        case .basicAttack(let power, let name):
            let target = pickHeroTarget()
            doEnemyAttack(foe: foe, target: target, power: power, name: name, element: .physical, isAoE: false)

        case .heavyAttack(let power, let name):
            let target = pickHeroTarget()
            doEnemyAttack(foe: foe, target: target, power: Int(Double(power) * 1.15), name: name, element: .physical, isAoE: false)

        case .aoeAttack(let power, let name, let element):
            announce("\(foe.displayName) uses \(name)!", color: element.color)
            AudioEngine.shared.sfx(.enemySpell)
            activeEffect = EffectInstance(animation: aoeAnim(for: element),
                                          element: element,
                                          targets: party.filter { !$0.isDead }.map { $0.id },
                                          onAllies: true)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) { [weak self] in self?.activeEffect = nil }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
                guard let self = self else { return }
                for hero in self.party where !hero.isDead {
                    let dmg = DamageFormula.enemyToHero(attackPower: power, source: foe, target: hero, isMagic: true, element: element, isAoE: true, enraged: self.enragedEnemies.contains(foe.id))
                    hero.take(damage: dmg)
                    self.spawnFloating(amount: dmg, color: element.color, critical: false, target: hero.id)
                }
                self.shake(intensity: 16)
                self.nextTurn()
            }

        case .statusStrike(let power, let name, let status, let chance):
            let target = pickHeroTarget()
            announce("\(foe.displayName) uses \(name)!", color: .purple)
            AudioEngine.shared.sfx(.enemyAttack)
            let dmg = DamageFormula.enemyToHero(attackPower: power, source: foe, target: target, isMagic: false, element: .physical, isAoE: false, enraged: enragedEnemies.contains(foe.id))
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                guard let self = self else { return }
                target.take(damage: dmg)
                self.spawnFloating(amount: dmg, color: .red, critical: false, target: target.id)
                if Double.random(in: 0...1) < chance {
                    target.grant(status, turns: 3)
                    self.announce("\(target.name) is \(status.rawValue.uppercased())!", color: .purple)
                }
                self.shake(intensity: 8)
                self.nextTurn()
            }

        case .heal(let power, let name):
            announce("\(foe.displayName) uses \(name)!", color: .green)
            AudioEngine.shared.sfx(.heal)
            let amount = power
            foe.hp = min(foe.maxHP, foe.hp + amount)
            spawnFloating(amount: amount, color: .green, critical: false, target: foe.id)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in self?.nextTurn() }

        case .enrage:
            announce("\(foe.displayName) ENRAGES!", color: .red)
            AudioEngine.shared.sfx(.enemySpell)
            enragedEnemies.insert(foe.id)
            shake(intensity: 22)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in self?.nextTurn() }
        }
    }

    private func doEnemyAttack(foe: Enemy, target: Character, power: Int, name: String, element: Element, isAoE: Bool) {
        announce("\(foe.displayName) uses \(name)!", color: .white)
        AudioEngine.shared.sfx(.enemyAttack)
        let dmg = DamageFormula.enemyToHero(attackPower: power, source: foe, target: target, isMagic: false, element: element, isAoE: isAoE, enraged: enragedEnemies.contains(foe.id))
        activeEffect = EffectInstance(animation: .slash, element: .physical, targets: [target.id], onAllies: true)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) { [weak self] in self?.activeEffect = nil }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) { [weak self] in
            guard let self = self else { return }
            target.take(damage: dmg)
            self.spawnFloating(amount: dmg, color: .red, critical: false, target: target.id)
            self.shake(intensity: 10)
            self.nextTurn()
        }
    }

    private func aoeAnim(for element: Element) -> AbilityAnimation {
        switch element {
        case .fire: return .fireBurst
        case .ice: return .iceShards
        case .thunder: return .thunderbolt
        case .dark: return .shadowWave
        case .holy: return .holyBeam
        case .wind: return .windCutter
        case .poison: return .shadowWave
        default: return .meteor
        }
    }

    private var moveCursors: [UUID: Int] = [:]
    private func pickEnemyMove(_ foe: Enemy) -> AIAction {
        // Bosses cycle through their pattern in order so battles feel scripted;
        // regulars pick at random.
        if foe.archetype.isBoss {
            let cursor = (moveCursors[foe.id] ?? 0)
            let move = foe.aiPattern[cursor % foe.aiPattern.count]
            moveCursors[foe.id] = cursor + 1
            return move
        } else {
            return foe.aiPattern.randomElement() ?? .basicAttack(power: 14, name: "Strike")
        }
    }

    private func pickHeroTarget() -> Character {
        // Prefer provoke target if any party member has provoke.
        if let provoker = party.first(where: { $0.status.contains(.provoke) && !$0.isDead }) {
            return provoker
        }
        // Prefer low HP heroes for some danger.
        let alive = party.filter { !$0.isDead }
        let sorted = alive.sorted { $0.hpRatio < $1.hpRatio }
        if Int.random(in: 0..<10) < 4, let weakest = sorted.first {
            return weakest
        }
        return alive.randomElement() ?? party[0]
    }

    // MARK: - Turn advancement

    private func nextTurn() {
        currentTurn += 1
        targetingPrompt = nil
        heroSelected = nil
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) { [weak self] in self?.advance() }
    }

    private func finish(victory: Bool) {
        if isOver { return }
        isOver = true
        if victory {
            let exp = enemies.reduce(0) { $0 + $1.expReward }
            announce("VICTORY!", color: .yellow)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.onResolved?(.victory(expTotal: exp))
            }
        } else {
            announce("The party has fallen…", color: .red)
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.4) {
                self.onResolved?(.defeat)
            }
        }
    }

    // MARK: - Effects helpers

    func announce(_ text: String, color: Color) {
        let entry = BattleLogEntry(text: text, color: color)
        log.append(entry)
        if log.count > 6 { log.removeFirst(log.count - 6) }
    }

    private func spawnFloating(amount: Int, color: Color, critical: Bool, target: UUID) {
        let n = FloatingNumber(amount: amount, color: color, critical: critical, targetID: target)
        floatingNumbers.append(n)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) { [weak self] in
            self?.floatingNumbers.removeAll { $0.id == n.id }
        }
    }

    private func shake(intensity: CGFloat) {
        screenShake = intensity
        withAnimation(.easeOut(duration: 0.35)) { screenShake = 0 }
    }
}

struct TargetingPrompt: Equatable {
    let ability: Ability?
    let item: ItemKind?
    let mode: TargetingMode
}
