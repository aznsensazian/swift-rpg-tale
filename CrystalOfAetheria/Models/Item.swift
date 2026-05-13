import SwiftUI

enum ItemKind: String, Codable {
    case potion       // HP small
    case hiPotion     // HP large
    case xPotion      // HP full
    case ether        // MP small
    case turbo        // MP large
    case elixir       // HP+MP full
    case phoenixDown  // revive
    case antidote     // cure poison
    case remedy       // cure all status
    case megaBomb     // damage
    case grenade      // small AoE damage
    case potionShard  // permanent stat up consumable

    var displayName: String {
        switch self {
        case .potion:      return "Potion"
        case .hiPotion:    return "Hi-Potion"
        case .xPotion:     return "X-Potion"
        case .ether:       return "Ether"
        case .turbo:       return "Turbo Ether"
        case .elixir:      return "Elixir"
        case .phoenixDown: return "Phoenix Down"
        case .antidote:    return "Antidote"
        case .remedy:      return "Remedy"
        case .megaBomb:    return "Mega Bomb"
        case .grenade:     return "Grenade"
        case .potionShard: return "Crystal Shard"
        }
    }

    var glyph: String {
        switch self {
        case .potion, .hiPotion, .xPotion: return "🧪"
        case .ether, .turbo:               return "💧"
        case .elixir:                      return "🍶"
        case .phoenixDown:                 return "🪶"
        case .antidote:                    return "🌿"
        case .remedy:                      return "📜"
        case .megaBomb:                    return "💣"
        case .grenade:                     return "🔥"
        case .potionShard:                 return "✨"
        }
    }

    var description: String {
        switch self {
        case .potion:      return "Restores 80 HP to one ally."
        case .hiPotion:    return "Restores 250 HP to one ally."
        case .xPotion:     return "Fully restores one ally's HP."
        case .ether:       return "Restores 40 MP to one ally."
        case .turbo:       return "Restores 120 MP to one ally."
        case .elixir:      return "Fully restores HP and MP to one ally."
        case .phoenixDown: return "Revives a fallen ally with half HP."
        case .antidote:    return "Cures Poison from one ally."
        case .remedy:      return "Cures all status afflictions from one ally."
        case .megaBomb:    return "Hurls fire at all enemies for heavy damage."
        case .grenade:     return "Hurls explosive at one enemy."
        case .potionShard: return "Hardens the user's resolve. +5 Max HP permanently."
        }
    }

    var targeting: TargetingMode {
        switch self {
        case .potion, .hiPotion, .xPotion, .ether, .turbo, .elixir,
             .phoenixDown, .antidote, .remedy, .potionShard:
            return .singleAlly
        case .megaBomb:
            return .allEnemies
        case .grenade:
            return .singleEnemy
        }
    }

    var color: Color {
        switch self {
        case .potion, .hiPotion, .xPotion: return Color.green
        case .ether, .turbo:               return Color.blue
        case .elixir:                      return Color.yellow
        case .phoenixDown:                 return Color.orange
        case .antidote:                    return Color.mint
        case .remedy:                      return Color.cyan
        case .megaBomb, .grenade:          return Color.red
        case .potionShard:                 return Color.white
        }
    }
}

struct ItemStack: Identifiable, Codable {
    let id = UUID()
    var kind: ItemKind
    var count: Int
}

/// The shared party inventory.
final class Inventory: ObservableObject, Codable {
    @Published var stacks: [ItemStack]

    enum CodingKeys: String, CodingKey { case stacks }

    init(stacks: [ItemStack] = []) { self.stacks = stacks }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.stacks = try c.decode([ItemStack].self, forKey: .stacks)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(stacks, forKey: .stacks)
    }

    func add(_ kind: ItemKind, count: Int = 1) {
        if let idx = stacks.firstIndex(where: { $0.kind == kind }) {
            stacks[idx].count += count
        } else {
            stacks.append(ItemStack(kind: kind, count: count))
        }
    }

    @discardableResult
    func consume(_ kind: ItemKind) -> Bool {
        guard let idx = stacks.firstIndex(where: { $0.kind == kind }) else { return false }
        guard stacks[idx].count > 0 else { return false }
        stacks[idx].count -= 1
        if stacks[idx].count == 0 { stacks.remove(at: idx) }
        return true
    }

    func count(_ kind: ItemKind) -> Int {
        stacks.first(where: { $0.kind == kind })?.count ?? 0
    }

    static func starter() -> Inventory {
        Inventory(stacks: [
            ItemStack(kind: .potion, count: 8),
            ItemStack(kind: .hiPotion, count: 3),
            ItemStack(kind: .ether, count: 4),
            ItemStack(kind: .phoenixDown, count: 2),
            ItemStack(kind: .antidote, count: 3),
            ItemStack(kind: .grenade, count: 2),
        ])
    }
}
