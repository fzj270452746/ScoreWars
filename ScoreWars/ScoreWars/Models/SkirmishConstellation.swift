//
//  SkirmishConstellation.swift
//  ScoreWars
//
//  Game state and mode models
//

import Foundation

// MARK: - Duel Paradigm (Game Mode)
enum DuelParadigm: String, CaseIterable, Codable {
    case zenith = "Maximum"    // Maximum mode - highest score wins
    case nadir = "Minimum"     // Minimum mode - lowest score wins

    var emblematicTitle: String {
        switch self {
        case .zenith: return "ZENITH MODE"
        case .nadir: return "NADIR MODE"
        }
    }

    var strategyGuidance: String {
        switch self {
        case .zenith: return "Select tiles to MAXIMIZE your total"
        case .nadir: return "Select tiles to MINIMIZE your total"
        }
    }

    var iconSystemName: String {
        switch self {
        case .zenith: return "arrow.up.circle.fill"
        case .nadir: return "arrow.down.circle.fill"
        }
    }
}

// MARK: - Arithmetic Vessel (Operator)
enum ArithmeticVessel: String, CaseIterable, Codable {
    case amalgamation = "Addition"       // +
    case diminution = "Subtraction"      // -
    case proliferation = "Multiplication" // ×

    var symbolicGlyph: String {
        switch self {
        case .amalgamation: return "+"
        case .diminution: return "−"
        case .proliferation: return "×"
        }
    }

    var iconSystemName: String {
        switch self {
        case .amalgamation: return "plus.circle.fill"
        case .diminution: return "minus.circle.fill"
        case .proliferation: return "multiply.circle.fill"
        }
    }

    func computeAggregate(constituents: [Int]) -> Int {
        guard !constituents.isEmpty else { return 0 }

        switch self {
        case .amalgamation:
            return constituents.reduce(0, +)
        case .diminution:
            guard let initial = constituents.first else { return 0 }
            return constituents.dropFirst().reduce(initial, -)
        case .proliferation:
            return constituents.reduce(1, *)
        }
    }
}

// MARK: - Territorial Demarcation (Zone)
enum TerritorialDemarcation: String, CaseIterable, Codable {
    case alphaEnclave = "A"  // Player zone
    case betaEnclave = "B"   // System zone 1
    case gammaEnclave = "C"  // System zone 2

    var chromaticIdentifier: String {
        switch self {
        case .alphaEnclave: return "#E74C3C"  // Red
        case .betaEnclave: return "#3498DB"   // Blue
        case .gammaEnclave: return "#27AE60"  // Green
        }
    }

    var isPlayerControlled: Bool {
        return self == .alphaEnclave
    }
}

// MARK: - Skirmish Constellation (Game State)
class SkirmishConstellation: Codable {
    var paradigm: DuelParadigm
    var arithmeticVessel: ArithmeticVessel
    var availableTrove: [CeramicShard]
    var alphaAllocation: [CeramicShard]
    var betaAllocation: [CeramicShard]
    var gammaAllocation: [CeramicShard]
    var isPlayerPhaseComplete: Bool
    var isDistributionComplete: Bool

    init(paradigm: DuelParadigm, arithmeticVessel: ArithmeticVessel) {
        self.paradigm = paradigm
        self.arithmeticVessel = arithmeticVessel
        self.availableTrove = ShardFoundry.forgeRandomSubset(quantity: 9)
        self.alphaAllocation = []
        self.betaAllocation = []
        self.gammaAllocation = []
        self.isPlayerPhaseComplete = false
        self.isDistributionComplete = false
    }

    func computeZoneAggregate(for demarcation: TerritorialDemarcation) -> Int {
        let shards: [CeramicShard]
        switch demarcation {
        case .alphaEnclave: shards = alphaAllocation
        case .betaEnclave: shards = betaAllocation
        case .gammaEnclave: shards = gammaAllocation
        }
        let values = shards.map { $0.numericalWorth }
        return arithmeticVessel.computeAggregate(constituents: values)
    }

    func determineVictorHierarchy() -> [(TerritorialDemarcation, Int, Int)] {
        let zones: [TerritorialDemarcation] = [.alphaEnclave, .betaEnclave, .gammaEnclave]
        var standings = zones.map { ($0, computeZoneAggregate(for: $0)) }

        // Sort based on paradigm
        switch paradigm {
        case .zenith:
            standings.sort { $0.1 > $1.1 }  // Highest first
        case .nadir:
            standings.sort { $0.1 < $1.1 }  // Lowest first
        }

        // Assign points: 1st = 10, 2nd = 5, 3rd = 0
        let pointMapping = [10, 5, 0]
        return standings.enumerated().map { (index, element) in
            (element.0, element.1, pointMapping[index])
        }
    }
}

// MARK: - Chronicle Ledger (Score Record)
struct ChronicleLedger: Codable, Identifiable {
    let id: String
    let paradigm: DuelParadigm
    let alphaAccrual: Int
    let betaAccrual: Int
    let gammaAccrual: Int
    let epochTimestamp: Date
    let triumphantZone: TerritorialDemarcation

    init(paradigm: DuelParadigm, alphaAccrual: Int, betaAccrual: Int, gammaAccrual: Int, triumphantZone: TerritorialDemarcation) {
        self.id = UUID().uuidString
        self.paradigm = paradigm
        self.alphaAccrual = alphaAccrual
        self.betaAccrual = betaAccrual
        self.gammaAccrual = gammaAccrual
        self.epochTimestamp = Date()
        self.triumphantZone = triumphantZone
    }

    var aggregateScore: Int {
        return alphaAccrual + betaAccrual + gammaAccrual
    }
}

// MARK: - Session Accumulator (Running Score)
class SessionAccumulator: Codable {
    var alphaTotal: Int = 0
    var betaTotal: Int = 0
    var gammaTotal: Int = 0
    var roundsPlayed: Int = 0

    func incorporateRoundResult(_ hierarchy: [(TerritorialDemarcation, Int, Int)]) {
        for (zone, _, points) in hierarchy {
            switch zone {
            case .alphaEnclave: alphaTotal += points
            case .betaEnclave: betaTotal += points
            case .gammaEnclave: gammaTotal += points
            }
        }
        roundsPlayed += 1
    }

    func determineSessionVictor() -> TerritorialDemarcation {
        let scores = [
            (TerritorialDemarcation.alphaEnclave, alphaTotal),
            (.betaEnclave, betaTotal),
            (.gammaEnclave, gammaTotal)
        ]
        return scores.max(by: { $0.1 < $1.1 })?.0 ?? .alphaEnclave
    }

    func resetAccumulator() {
        alphaTotal = 0
        betaTotal = 0
        gammaTotal = 0
        roundsPlayed = 0
    }
}
