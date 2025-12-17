//
//  ChronicleVault.swift
//  ScoreWars
//
//  Score persistence and leaderboard management
//

import Foundation

// MARK: - Chronicle Vault (Score Persistence Manager)
class ChronicleVault {
    static let shared = ChronicleVault()

    private let archiveKey = "ScoreWars_ChronicleLedgers"
    private let userDefaults = UserDefaults.standard
    private var cachedLedgers: [ChronicleLedger] = []

    private init() {
        retrieveCachedLedgers()
    }

    // MARK: - Retrieval
    private func retrieveCachedLedgers() {
        guard let data = userDefaults.data(forKey: archiveKey),
              let ledgers = try? JSONDecoder().decode([ChronicleLedger].self, from: data) else {
            cachedLedgers = []
            return
        }
        cachedLedgers = ledgers
    }

    func retrieveAllLedgers() -> [ChronicleLedger] {
        return cachedLedgers.sorted { $0.epochTimestamp > $1.epochTimestamp }
    }

    func retrieveLedgers(for paradigm: DuelParadigm) -> [ChronicleLedger] {
        return cachedLedgers
            .filter { $0.paradigm == paradigm }
            .sorted { $0.aggregateScore > $1.aggregateScore }
    }

    func retrieveZenithLedgers() -> [ChronicleLedger] {
        return retrieveLedgers(for: .zenith)
    }

    func retrieveNadirLedgers() -> [ChronicleLedger] {
        return retrieveLedgers(for: .nadir)
    }

    // MARK: - Inscription
    func inscribeLedger(_ ledger: ChronicleLedger) {
        cachedLedgers.append(ledger)
        persistLedgers()
    }

    private func persistLedgers() {
        guard let data = try? JSONEncoder().encode(cachedLedgers) else { return }
        userDefaults.set(data, forKey: archiveKey)
    }

    // MARK: - Statistics
    func computeAggregateStatistics() -> VaultStatistics {
        let totalSessions = cachedLedgers.count
        let zenithSessions = cachedLedgers.filter { $0.paradigm == .zenith }.count
        let nadirSessions = cachedLedgers.filter { $0.paradigm == .nadir }.count

        let playerVictories = cachedLedgers.filter { $0.triumphantZone == .alphaEnclave }.count
        let victoryPercentage = totalSessions > 0 ? Double(playerVictories) / Double(totalSessions) * 100 : 0

        let highestAlphaScore = cachedLedgers.map { $0.alphaAccrual }.max() ?? 0
        let averageAlphaScore = totalSessions > 0 ? cachedLedgers.map { $0.alphaAccrual }.reduce(0, +) / totalSessions : 0

        return VaultStatistics(
            totalSessions: totalSessions,
            zenithSessions: zenithSessions,
            nadirSessions: nadirSessions,
            playerVictories: playerVictories,
            victoryPercentage: victoryPercentage,
            highestAlphaScore: highestAlphaScore,
            averageAlphaScore: averageAlphaScore
        )
    }

    // MARK: - Maintenance
    func purgeLedger(_ ledger: ChronicleLedger) {
        cachedLedgers.removeAll { $0.id == ledger.id }
        persistLedgers()
    }

    func purgeAllLedgers() {
        cachedLedgers.removeAll()
        persistLedgers()
    }

    func purgeLedgers(for paradigm: DuelParadigm) {
        cachedLedgers.removeAll { $0.paradigm == paradigm }
        persistLedgers()
    }
}

// MARK: - Vault Statistics
struct VaultStatistics {
    let totalSessions: Int
    let zenithSessions: Int
    let nadirSessions: Int
    let playerVictories: Int
    let victoryPercentage: Double
    let highestAlphaScore: Int
    let averageAlphaScore: Int
}

// MARK: - Formatting Extensions
extension ChronicleLedger {
    var formattedTimestamp: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: epochTimestamp)
    }

    var relativeTimestamp: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: epochTimestamp, relativeTo: Date())
    }

    var resultSummary: String {
        let zones = [
            ("A", alphaAccrual),
            ("B", betaAccrual),
            ("C", gammaAccrual)
        ]
        return zones.map { "\($0.0): \($0.1)" }.joined(separator: " | ")
    }
}
