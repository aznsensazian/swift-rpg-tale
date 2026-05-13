import SwiftUI

struct BattleView: View {
    @EnvironmentObject var game: GameState

    var body: some View {
        if let battle = game.currentBattle {
            BattleSceneView(battle: battle)
        } else {
            ProgressView()
        }
    }
}

struct BattleSceneView: View {
    @ObservedObject var battle: BattleEngine
    @EnvironmentObject var game: GameState

    @State private var commandMode: CommandMode = .root
    @State private var pendingAbility: Ability?
    @State private var pendingItem: ItemKind?

    enum CommandMode { case root, abilities, items, targetEnemy, targetAlly }

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let region = game.currentEncounter?.region ?? .verdwood
            let isBoss = battle.isBoss

            ZStack {
                BackgroundView(region: region, bossActive: isBoss)

                // Enemies
                enemyLayout(width: w, height: h)

                // Heroes
                heroLayout(width: w, height: h)

                // Floating numbers
                ForEach(battle.floatingNumbers) { n in
                    let pos = position(for: n.targetID, width: w, height: h)
                    FloatingNumberView(value: n.amount, color: n.color, critical: n.critical)
                        .position(x: pos.x, y: pos.y - 30)
                }

                // Active effect overlay
                if let eff = battle.activeEffect {
                    AbilityEffectOverlay(effect: eff)
                }

                // Battle log
                VStack(spacing: 2) {
                    ForEach(battle.log.suffix(4)) { entry in
                        Text(entry.text)
                            .font(.system(size: 12, weight: .heavy))
                            .foregroundColor(entry.color)
                            .padding(.horizontal, 10).padding(.vertical, 4)
                            .background(Color.black.opacity(0.55))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 12)
                .padding(.top, 10)
                .frame(maxHeight: .infinity, alignment: .top)

                // Boss banner
                if isBoss {
                    Text(battle.enemies.first?.displayName ?? "")
                        .font(.system(size: 18, weight: .heavy, design: .serif))
                        .foregroundColor(.red)
                        .shadow(color: .red, radius: 6)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 78)
                        .frame(maxHeight: .infinity, alignment: .top)
                }

                // Bottom command bar
                VStack {
                    Spacer()
                    commandBar
                        .padding(.horizontal, 10)
                        .padding(.bottom, 8)
                }
            }
            .offset(x: CGFloat.random(in: -battle.screenShake...battle.screenShake),
                    y: CGFloat.random(in: -battle.screenShake...battle.screenShake))
        }
    }

    // MARK: - Layout

    @ViewBuilder
    private func enemyLayout(width: CGFloat, height: CGFloat) -> some View {
        // Spread enemies horizontally in the upper third
        let count = battle.enemies.count
        ForEach(Array(battle.enemies.enumerated()), id: \.element.id) { i, foe in
            let pos = enemyPosition(index: i, count: count, width: width, height: height)
            let size: CGFloat = foe.archetype.isBoss ? 220 : (count >= 3 ? 90 : 110)
            VStack(spacing: 4) {
                EnemySprite(enemy: foe, size: size)
                if !foe.isDead {
                    VStack(spacing: 2) {
                        Text(foe.displayName)
                            .font(.system(size: 10, weight: .heavy))
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 2)
                        EnemyHPBar(foe: foe)
                            .frame(width: foe.archetype.isBoss ? 200 : 80)
                    }
                }
            }
            .position(pos)
            .onTapGesture {
                if commandMode == .targetEnemy { applyTargetEnemy(foe) }
            }
            .overlay(
                Group {
                    if commandMode == .targetEnemy && !foe.isDead {
                        Circle().stroke(Color.yellow, lineWidth: 3)
                            .frame(width: size + 20, height: size + 20)
                            .shadow(color: .yellow, radius: 8)
                            .position(pos)
                    }
                }
            )
        }
    }

    private func enemyPosition(index: Int, count: Int, width: CGFloat, height: CGFloat) -> CGPoint {
        let step = width / CGFloat(count + 1)
        return CGPoint(x: step * CGFloat(index + 1),
                       y: height * 0.36)
    }

    @ViewBuilder
    private func heroLayout(width: CGFloat, height: CGFloat) -> some View {
        let heroes = battle.party
        let count = heroes.count
        ForEach(Array(heroes.enumerated()), id: \.element.id) { i, hero in
            let pos = heroPosition(index: i, count: count, width: width, height: height)
            VStack(spacing: 2) {
                CharacterSprite(character: hero, size: 70,
                                attacking: false,
                                isCurrentActor: battle.heroSelected?.id == hero.id)
                    .frame(width: 70, height: 105)
                Text(hero.name)
                    .font(.system(size: 11, weight: .heavy))
                    .foregroundColor(hero.job.accent)
                    .shadow(color: .black, radius: 2)
            }
            .position(pos)
            .onTapGesture {
                if commandMode == .targetAlly { applyTargetAlly(hero) }
            }
            .overlay(
                Group {
                    if commandMode == .targetAlly {
                        Circle().stroke(Color.green, lineWidth: 3)
                            .frame(width: 90, height: 90)
                            .shadow(color: .green, radius: 8)
                            .position(pos)
                    }
                }
            )
        }
    }

    private func heroPosition(index: Int, count: Int, width: CGFloat, height: CGFloat) -> CGPoint {
        let safeCount = max(1, count)
        let i = max(0, min(index, safeCount - 1))
        return CGPoint(x: width * (0.16 + 0.17 * CGFloat(i)),
                       y: height * 0.66)
    }

    private func position(for id: UUID, width: CGFloat, height: CGFloat) -> CGPoint {
        if let foeIdx = battle.enemies.firstIndex(where: { $0.id == id }) {
            return enemyPosition(index: foeIdx, count: battle.enemies.count, width: width, height: height)
        }
        if let hIdx = battle.party.firstIndex(where: { $0.id == id }) {
            return heroPosition(index: hIdx, count: battle.party.count, width: width, height: height)
        }
        return CGPoint(x: width / 2, y: height / 2)
    }

    // MARK: - Command bar

    @ViewBuilder
    private var commandBar: some View {
        VStack(spacing: 6) {
            // Party HP/MP strip
            HStack(spacing: 6) {
                ForEach(battle.party) { hero in
                    HeroStatusChip(hero: hero, current: battle.heroSelected?.id == hero.id)
                }
            }
            // Command panel
            commandPanel
                .frame(maxWidth: .infinity)
                .background(Color.black.opacity(0.75))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.white.opacity(0.2), lineWidth: 1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .opacity(battle.awaitingInput ? 1 : 0.55)
                .disabled(!battle.awaitingInput)
        }
    }

    @ViewBuilder
    private var commandPanel: some View {
        switch commandMode {
        case .root:
            rootCommands
        case .abilities:
            abilitiesCommands
        case .items:
            itemsCommands
        case .targetEnemy:
            targetingPrompt(message: "Choose target", color: .yellow) {
                cancelToRoot()
            }
        case .targetAlly:
            targetingPrompt(message: "Choose ally", color: .green) {
                cancelToRoot()
            }
        }
    }

    @ViewBuilder
    private var rootCommands: some View {
        if let hero = battle.heroSelected {
            HStack(spacing: 6) {
                cmdButton(hero.job.attackVerb, color: hero.job.accent) {
                    pendingAbility = basicAttack(for: hero)
                    commandMode = .targetEnemy
                }
                cmdButton("Skill / Spell", color: .blue) {
                    commandMode = .abilities
                }
                cmdButton("Item", color: .green) {
                    commandMode = .items
                }
                cmdButton("Defend", color: .gray) {
                    battle.playerDefends()
                    resetCommandMode()
                }
                cmdButton(battle.isBoss ? "—" : "Flee", color: .red) {
                    if battle.isBoss {
                        AudioEngine.shared.sfx(.cancel)
                    } else {
                        battle.playerFlees()
                        resetCommandMode()
                    }
                }
                .opacity(battle.isBoss ? 0.4 : 1)
            }
            .padding(8)
        } else {
            HStack { Spacer(); Text("…"); Spacer() }
                .foregroundColor(.white)
                .padding()
        }
    }

    @ViewBuilder
    private var abilitiesCommands: some View {
        if let hero = battle.heroSelected {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    Button(action: { AudioEngine.shared.sfx(.cancel); commandMode = .root }) {
                        Text("◀ Back")
                            .font(.system(size: 11, weight: .heavy))
                            .padding(8)
                            .background(Color.white.opacity(0.1))
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                    ForEach(hero.abilities, id: \.id) { ab in
                        abilityButton(ab, hero: hero)
                    }
                    if hero.limitReady {
                        abilityButton(hero.limitBreak, hero: hero, isLimit: true)
                    }
                }
                .padding(8)
            }
        }
    }

    @ViewBuilder
    private func abilityButton(_ ab: Ability, hero: Character, isLimit: Bool = false) -> some View {
        Button(action: {
            AudioEngine.shared.sfx(.cursor)
            pendingAbility = ab
            switch ab.targeting {
            case .singleEnemy:
                commandMode = .targetEnemy
            case .allEnemies:
                applyTargetEnemy(nil) // null = AoE
            case .singleAlly:
                commandMode = .targetAlly
            case .allAllies, .selfOnly:
                applyTargetAlly(hero)
            }
        }) {
            VStack(spacing: 2) {
                HStack(spacing: 3) {
                    Text(ab.element.glyph).font(.system(size: 10))
                    Text(ab.name).font(.system(size: 11, weight: .heavy))
                }
                .foregroundColor(.white)
                Text(isLimit ? "LIMIT" : "MP \(ab.mpCost)")
                    .font(.system(size: 9, weight: .regular))
                    .foregroundColor(isLimit ? .yellow : .cyan)
            }
            .padding(.horizontal, 9).padding(.vertical, 6)
            .background(
                LinearGradient(colors: [ab.element.color.opacity(0.6),
                                        ab.element.color.opacity(0.2)],
                               startPoint: .top, endPoint: .bottom)
            )
            .overlay(RoundedRectangle(cornerRadius: 6)
                .stroke(isLimit ? Color.yellow : Color.white.opacity(0.4), lineWidth: isLimit ? 2 : 1))
            .clipShape(RoundedRectangle(cornerRadius: 6))
            .shadow(color: isLimit ? .yellow.opacity(0.6) : .clear, radius: isLimit ? 6 : 0)
            .opacity((hero.mp >= ab.mpCost || isLimit) ? 1 : 0.4)
        }
        .disabled(hero.mp < ab.mpCost && !isLimit)
    }

    @ViewBuilder
    private var itemsCommands: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 6) {
                Button(action: { AudioEngine.shared.sfx(.cancel); commandMode = .root }) {
                    Text("◀ Back")
                        .font(.system(size: 11, weight: .heavy))
                        .padding(8)
                        .background(Color.white.opacity(0.1))
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                }
                ForEach(game.inventory.stacks) { stack in
                    Button(action: {
                        AudioEngine.shared.sfx(.cursor)
                        pendingItem = stack.kind
                        switch stack.kind.targeting {
                        case .singleAlly:
                            commandMode = .targetAlly
                        case .singleEnemy:
                            commandMode = .targetEnemy
                        case .allEnemies:
                            applyTargetEnemy(nil)
                        default:
                            applyTargetAlly(battle.heroSelected ?? battle.party[0])
                        }
                    }) {
                        VStack(spacing: 2) {
                            HStack(spacing: 3) {
                                Text(stack.kind.glyph).font(.system(size: 12))
                                Text(stack.kind.displayName).font(.system(size: 11, weight: .heavy))
                            }
                            .foregroundColor(.white)
                            Text("×\(stack.count)").font(.system(size: 10, weight: .heavy)).foregroundColor(stack.kind.color)
                        }
                        .padding(.horizontal, 9).padding(.vertical, 6)
                        .background(Color.black.opacity(0.5))
                        .overlay(RoundedRectangle(cornerRadius: 6)
                            .stroke(stack.kind.color.opacity(0.6), lineWidth: 1))
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                    }
                }
                if game.inventory.stacks.isEmpty {
                    Text("(No items)").foregroundColor(.gray).font(.system(size: 11)).padding(8)
                }
            }
            .padding(8)
        }
    }

    @ViewBuilder
    private func targetingPrompt(message: String, color: Color, onCancel: @escaping () -> Void) -> some View {
        HStack {
            Text(message)
                .font(.system(size: 14, weight: .heavy))
                .foregroundColor(color)
                .shadow(color: color, radius: 4)
            Spacer()
            Button(action: { AudioEngine.shared.sfx(.cancel); onCancel() }) {
                Text("◀ Cancel")
                    .font(.system(size: 11, weight: .heavy))
                    .padding(6)
                    .background(Color.white.opacity(0.1))
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            }
        }
        .padding(10)
    }

    private func cmdButton(_ label: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: { AudioEngine.shared.sfx(.cursor); action() }) {
            Text(label)
                .font(.system(size: 12, weight: .heavy))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(color.opacity(0.7))
                .clipShape(RoundedRectangle(cornerRadius: 6))
        }
    }

    // MARK: - Selection helpers

    private func basicAttack(for hero: Character) -> Ability {
        // Use the first ability in the roster (usually their cheap attack)
        // or a synthetic 0-MP attack.
        return Ability(name: hero.job.attackVerb,
                       category: .skill, element: .physical,
                       mpCost: 0, basePower: 18,
                       targeting: .singleEnemy,
                       description: "A basic attack.",
                       animation: hero.job == .ranger ? .pierce : .slash)
    }

    private func applyTargetEnemy(_ foe: Enemy?) {
        if let ability = pendingAbility {
            battle.playerChose(ability: ability, target: foe)
        } else if let item = pendingItem {
            battle.playerChoseItem(item, target: foe, inventory: game.inventory)
        }
        resetCommandMode()
    }

    private func applyTargetAlly(_ hero: Character) {
        if let ability = pendingAbility {
            battle.playerChose(ability: ability, target: hero)
        } else if let item = pendingItem {
            battle.playerChoseItem(item, target: hero, inventory: game.inventory)
        }
        resetCommandMode()
    }

    private func cancelToRoot() {
        pendingAbility = nil
        pendingItem = nil
        commandMode = .root
    }

    private func resetCommandMode() {
        pendingAbility = nil
        pendingItem = nil
        commandMode = .root
    }
}

// MARK: - Hero status chip

private struct HeroStatusChip: View {
    @ObservedObject var hero: Character
    let current: Bool

    var body: some View {
        VStack(spacing: 2) {
            Text(hero.name)
                .font(.system(size: 10, weight: .heavy))
                .foregroundColor(hero.job.accent)
            HpMpBar(hp: hero.hp, maxHP: hero.maxHP, mp: hero.mp, maxMP: hero.maxMP)
                .frame(width: 64)
            HStack(spacing: 4) {
                Text("HP \(hero.hp)/\(hero.maxHP)")
                    .font(.system(size: 8, weight: .heavy)).foregroundColor(.white)
                Text("MP \(hero.mp)/\(hero.maxMP)")
                    .font(.system(size: 8, weight: .heavy)).foregroundColor(.cyan)
            }
            if hero.limitReady {
                Text("LIMIT")
                    .font(.system(size: 8, weight: .heavy)).foregroundColor(.yellow)
                    .shadow(color: .yellow, radius: 3)
            }
        }
        .padding(.horizontal, 6).padding(.vertical, 4)
        .background(current ? hero.job.accent.opacity(0.35) : Color.black.opacity(0.6))
        .overlay(RoundedRectangle(cornerRadius: 6).stroke(current ? hero.job.accent : Color.white.opacity(0.15), lineWidth: 1))
        .clipShape(RoundedRectangle(cornerRadius: 6))
        .opacity(hero.isDead ? 0.4 : 1)
    }
}

private struct EnemyHPBar: View {
    @ObservedObject var foe: Enemy

    var body: some View {
        ZStack(alignment: .leading) {
            Capsule().fill(Color.black.opacity(0.6)).frame(height: 5)
            Capsule().fill(LinearGradient(colors: [Color.red, Color.orange],
                                          startPoint: .leading, endPoint: .trailing))
                .frame(width: max(1, CGFloat(foe.hpRatio) * (foe.archetype.isBoss ? 200 : 80)), height: 5)
        }
    }
}
