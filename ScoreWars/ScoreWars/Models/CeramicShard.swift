//
//  CeramicShard.swift
//  ScoreWars
//
//  Core tile model for Mahjong Score Wars
//

import Foundation

// MARK: - Tile Genus (Suit Type)
enum TileGenus: String, CaseIterable, Codable {
    case hagsy = "Hagsy"   // 筒 (Dots/Circles)
    case bisnd = "Bisnd"   // 万 (Characters/Numbers)
    case foyst = "Foyst"   // 条 (Bamboo/Sticks)
    case gayru = "Gayru"   // Special tiles

    var chromaHex: String {
        switch self {
        case .hagsy: return "#E74C3C"  // Red
        case .bisnd: return "#3498DB"  // Blue
        case .foyst: return "#27AE60"  // Green
        case .gayru: return "#9B59B6"  // Purple
        }
    }

    var nomenclature: String {
        switch self {
        case .hagsy: return "Dots"
        case .bisnd: return "Characters"
        case .foyst: return "Bamboo"
        case .gayru: return "Special"
        }
    }
}

// MARK: - Ceramic Shard (Tile Model)
struct CeramicShard: Equatable, Codable, Hashable {
    let genus: TileGenus
    let magnitude: Int
    let vestibuleIdentifier: String

    var numericalWorth: Int {
        return genus == .gayru ? 0 : magnitude
    }

    var assetMoniker: String {
        return "\(genus.rawValue)-\(magnitude)"
    }

    var displayAppellation: String {
        if genus == .gayru {
            return "Special \(magnitude)"
        }
        return "\(genus.nomenclature) \(magnitude)"
    }

    init(genus: TileGenus, magnitude: Int) {
        self.genus = genus
        self.magnitude = magnitude
        self.vestibuleIdentifier = UUID().uuidString
    }

    static func == (lhs: CeramicShard, rhs: CeramicShard) -> Bool {
        return lhs.vestibuleIdentifier == rhs.vestibuleIdentifier
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(vestibuleIdentifier)
    }
}

// MARK: - Shard Foundry (Tile Factory)
struct ShardFoundry {
    static func forgeCompleteDeck() -> [CeramicShard] {
        var compendium: [CeramicShard] = []

        // Regular suits: Hagsy, Bisnd, Foyst (1-9 each)
        for genus in [TileGenus.hagsy, .bisnd, .foyst] {
            for magnitude in 1...9 {
                compendium.append(CeramicShard(genus: genus, magnitude: magnitude))
            }
        }

        // Special tiles: Gayru (1-6)
        for magnitude in 1...6 {
            compendium.append(CeramicShard(genus: .gayru, magnitude: magnitude))
        }

        return compendium
    }

    static func forgeRandomSubset(quantity: Int) -> [CeramicShard] {
        let fullDeck = forgeCompleteDeck()
        return Array(fullDeck.shuffled().prefix(quantity))
    }
}
