//
//  ChronicleArchiveController.swift
//  ScoreWars
//
//  Leaderboard screen showing game records
//

import UIKit

// MARK: - Chronicle Archive Controller (Leaderboard)
class ChronicleArchiveController: UIViewController {

    // MARK: - UI Elements
    private let gradientStratum = CAGradientLayer()
    private let headerContainer = UIView()
    private let backVessel = CircularVesselButton(diameter: 44)
    private let titleInscription = UILabel()

    private let segmentedControl = UISegmentedControl(items: ["Zenith", "Nadir"])
    private let tableVessel = UITableView()
    private let emptyStateVessel = UIView()
    private let emptyStateLabel = UILabel()
    private let emptyStateIcon = UIImageView()

    private let statisticsContainer = UIView()
    private let statisticsStack = UIStackView()

    private var currentParadigm: DuelParadigm = .zenith
    private var displayedLedgers: [ChronicleLedger] = []

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: false)
        constructArchiveArchitecture()
        refreshDisplayedLedgers()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientStratum.frame = view.bounds
    }

    // MARK: - Architecture Construction
    private func constructArchiveArchitecture() {
        applyGradientBackground()
        constructHeader()
        constructStatisticsSection()
        constructSegmentedControl()
        constructTableView()
        constructEmptyState()
    }

    private func applyGradientBackground() {
        gradientStratum.colors = ChromaPalette.imperialGradientColors
        gradientStratum.locations = [0.0, 0.5, 1.0]
        gradientStratum.startPoint = CGPoint(x: 0.5, y: 0)
        gradientStratum.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientStratum, at: 0)
    }

    private func constructHeader() {
        headerContainer.backgroundColor = ChromaPalette.shadowUmbra.withAlphaComponent(0.8)
        view.addSubview(headerContainer)
        headerContainer.translatesAutoresizingMaskIntoConstraints = false

        // Back button
        backVessel.embedIcon("chevron.left")
        backVessel.backgroundColor = ChromaPalette.buttonSecondary
        backVessel.addTarget(self, action: #selector(backTapped), for: .touchUpInside)
        headerContainer.addSubview(backVessel)
        backVessel.translatesAutoresizingMaskIntoConstraints = false

        // Title
        titleInscription.text = "LEADERBOARD"
        titleInscription.font = TypographyCodex.heroicHeadline()
        titleInscription.textColor = ChromaPalette.goldenPhoenix
        titleInscription.textAlignment = .center
        headerContainer.addSubview(titleInscription)
        titleInscription.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            headerContainer.topAnchor.constraint(equalTo: view.topAnchor),
            headerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerContainer.heightAnchor.constraint(equalToConstant: 110),

            backVessel.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor, constant: 16),
            backVessel.bottomAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: -16),
            backVessel.widthAnchor.constraint(equalToConstant: 44),
            backVessel.heightAnchor.constraint(equalToConstant: 44),

            titleInscription.centerXAnchor.constraint(equalTo: headerContainer.centerXAnchor),
            titleInscription.centerYAnchor.constraint(equalTo: backVessel.centerYAnchor)
        ])
    }

    private func constructStatisticsSection() {
        statisticsContainer.backgroundColor = ChromaPalette.shadowUmbra.withAlphaComponent(0.6)
        statisticsContainer.layer.cornerRadius = DimensionalSpectrum.cornerRadiusMedium
        view.addSubview(statisticsContainer)
        statisticsContainer.translatesAutoresizingMaskIntoConstraints = false

        statisticsStack.axis = .horizontal
        statisticsStack.distribution = .fillEqually
        statisticsStack.spacing = 8
        statisticsContainer.addSubview(statisticsStack)
        statisticsStack.translatesAutoresizingMaskIntoConstraints = false

        // Create stat items
        let statistics = ChronicleVault.shared.computeAggregateStatistics()

        let totalItem = createStatisticItem(title: "Total", value: "\(statistics.totalSessions)")
        let victoriesItem = createStatisticItem(title: "Wins", value: "\(statistics.playerVictories)")
        let rateItem = createStatisticItem(title: "Win Rate", value: String(format: "%.0f%%", statistics.victoryPercentage))
        let highScoreItem = createStatisticItem(title: "Best", value: "\(statistics.highestAlphaScore)")

        [totalItem, victoriesItem, rateItem, highScoreItem].forEach {
            statisticsStack.addArrangedSubview($0)
        }

        NSLayoutConstraint.activate([
            statisticsContainer.topAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: 16),
            statisticsContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            statisticsContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            statisticsContainer.heightAnchor.constraint(equalToConstant: 70),

            statisticsStack.topAnchor.constraint(equalTo: statisticsContainer.topAnchor, constant: 8),
            statisticsStack.leadingAnchor.constraint(equalTo: statisticsContainer.leadingAnchor, constant: 8),
            statisticsStack.trailingAnchor.constraint(equalTo: statisticsContainer.trailingAnchor, constant: -8),
            statisticsStack.bottomAnchor.constraint(equalTo: statisticsContainer.bottomAnchor, constant: -8)
        ])
    }

    private func createStatisticItem(title: String, value: String) -> UIView {
        let container = UIView()

        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = TypographyCodex.auxiliaryCaption()
        titleLabel.textColor = ChromaPalette.ivoryPearl.withAlphaComponent(0.7)
        titleLabel.textAlignment = .center
        container.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = TypographyCodex.compactNumeral()
        valueLabel.textColor = ChromaPalette.goldenPhoenix
        valueLabel.textAlignment = .center
        container.addSubview(valueLabel)
        valueLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            titleLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 4),
            titleLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),

            valueLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 2),
            valueLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor)
        ])

        return container
    }

    private func constructSegmentedControl() {
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.backgroundColor = ChromaPalette.shadowUmbra
        segmentedControl.selectedSegmentTintColor = ChromaPalette.crimsonDragon
        segmentedControl.setTitleTextAttributes([
            .foregroundColor: ChromaPalette.ivoryPearl.withAlphaComponent(0.7),
            .font: TypographyCodex.standardBody()
        ], for: .normal)
        segmentedControl.setTitleTextAttributes([
            .foregroundColor: ChromaPalette.ivoryPearl,
            .font: TypographyCodex.standardBody()
        ], for: .selected)
        segmentedControl.addTarget(self, action: #selector(segmentChanged), for: .valueChanged)
        view.addSubview(segmentedControl)
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            segmentedControl.topAnchor.constraint(equalTo: statisticsContainer.bottomAnchor, constant: 16),
            segmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            segmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            segmentedControl.heightAnchor.constraint(equalToConstant: 44)
        ])
    }

    private func constructTableView() {
        tableVessel.backgroundColor = .clear
        tableVessel.separatorStyle = .none
        tableVessel.delegate = self
        tableVessel.dataSource = self
        tableVessel.register(ChronicleLedgerCell.self, forCellReuseIdentifier: ChronicleLedgerCell.reuseIdentifier)
        tableVessel.showsVerticalScrollIndicator = false
        view.addSubview(tableVessel)
        tableVessel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            tableVessel.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 16),
            tableVessel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableVessel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableVessel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor)
        ])
    }

    private func constructEmptyState() {
        emptyStateVessel.backgroundColor = .clear
        emptyStateVessel.isHidden = true
        view.addSubview(emptyStateVessel)
        emptyStateVessel.translatesAutoresizingMaskIntoConstraints = false

        let iconConfig = UIImage.SymbolConfiguration(pointSize: 60, weight: .light)
        emptyStateIcon.image = UIImage(systemName: "trophy", withConfiguration: iconConfig)
        emptyStateIcon.tintColor = ChromaPalette.goldenPhoenix.withAlphaComponent(0.5)
        emptyStateIcon.contentMode = .scaleAspectFit
        emptyStateVessel.addSubview(emptyStateIcon)
        emptyStateIcon.translatesAutoresizingMaskIntoConstraints = false

        emptyStateLabel.text = "No records yet.\nPlay some games to see your scores here!"
        emptyStateLabel.font = TypographyCodex.standardBody()
        emptyStateLabel.textColor = ChromaPalette.ivoryPearl.withAlphaComponent(0.6)
        emptyStateLabel.textAlignment = .center
        emptyStateLabel.numberOfLines = 0
        emptyStateVessel.addSubview(emptyStateLabel)
        emptyStateLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            emptyStateVessel.topAnchor.constraint(equalTo: segmentedControl.bottomAnchor, constant: 16),
            emptyStateVessel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            emptyStateVessel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32),
            emptyStateVessel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),

            emptyStateIcon.centerXAnchor.constraint(equalTo: emptyStateVessel.centerXAnchor),
            emptyStateIcon.centerYAnchor.constraint(equalTo: emptyStateVessel.centerYAnchor, constant: -40),

            emptyStateLabel.topAnchor.constraint(equalTo: emptyStateIcon.bottomAnchor, constant: 16),
            emptyStateLabel.leadingAnchor.constraint(equalTo: emptyStateVessel.leadingAnchor),
            emptyStateLabel.trailingAnchor.constraint(equalTo: emptyStateVessel.trailingAnchor)
        ])
    }

    // MARK: - Data
    private func refreshDisplayedLedgers() {
        displayedLedgers = ChronicleVault.shared.retrieveLedgers(for: currentParadigm)
        tableVessel.reloadData()

        let isEmpty = displayedLedgers.isEmpty
        emptyStateVessel.isHidden = !isEmpty
        tableVessel.isHidden = isEmpty
    }

    // MARK: - Actions
    @objc private func backTapped() {
        HapticOrchestrator.shared.triggerLightImpact()
        navigationController?.popViewController(animated: true)
    }

    @objc private func segmentChanged() {
        HapticOrchestrator.shared.triggerSelectionChange()
        currentParadigm = segmentedControl.selectedSegmentIndex == 0 ? .zenith : .nadir
        refreshDisplayedLedgers()
    }
}

// MARK: - UITableViewDataSource
extension ChronicleArchiveController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return displayedLedgers.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: ChronicleLedgerCell.reuseIdentifier, for: indexPath) as? ChronicleLedgerCell else {
            return UITableViewCell()
        }

        let ledger = displayedLedgers[indexPath.row]
        cell.configureLedger(ledger, rank: indexPath.row + 1)
        return cell
    }
}

// MARK: - UITableViewDelegate
extension ChronicleArchiveController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 100
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, completion in
            guard let self = self else { return }
            let ledger = self.displayedLedgers[indexPath.row]
            ChronicleVault.shared.purgeLedger(ledger)
            self.refreshDisplayedLedgers()
            completion(true)
        }
        deleteAction.backgroundColor = ChromaPalette.crimsonDragon

        return UISwipeActionsConfiguration(actions: [deleteAction])
    }
}

// MARK: - Chronicle Ledger Cell
class ChronicleLedgerCell: UITableViewCell {
    static let reuseIdentifier = "ChronicleLedgerCell"

    private let cardContainer = UIView()
    private let rankBadge = UILabel()
    private let timestampLabel = UILabel()
    private let paradigmLabel = UILabel()
    private let scoresStack = UIStackView()
    private let alphaScoreLabel = UILabel()
    private let betaScoreLabel = UILabel()
    private let gammaScoreLabel = UILabel()
    private let victorIndicator = UIImageView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        constructCellArchitecture()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        constructCellArchitecture()
    }

    private func constructCellArchitecture() {
        backgroundColor = .clear
        selectionStyle = .none

        // Card container
        cardContainer.backgroundColor = ChromaPalette.shadowUmbra.withAlphaComponent(0.8)
        cardContainer.layer.cornerRadius = DimensionalSpectrum.cornerRadiusMedium
        cardContainer.layer.borderWidth = 1
        cardContainer.layer.borderColor = ChromaPalette.goldenPhoenix.withAlphaComponent(0.2).cgColor
        contentView.addSubview(cardContainer)
        cardContainer.translatesAutoresizingMaskIntoConstraints = false

        // Rank badge
        rankBadge.font = TypographyCodex.prominentLabel()
        rankBadge.textColor = ChromaPalette.goldenPhoenix
        rankBadge.textAlignment = .center
        cardContainer.addSubview(rankBadge)
        rankBadge.translatesAutoresizingMaskIntoConstraints = false

        // Timestamp
        timestampLabel.font = TypographyCodex.auxiliaryCaption()
        timestampLabel.textColor = ChromaPalette.ivoryPearl.withAlphaComponent(0.6)
        cardContainer.addSubview(timestampLabel)
        timestampLabel.translatesAutoresizingMaskIntoConstraints = false

        // Paradigm
        paradigmLabel.font = TypographyCodex.auxiliaryCaption()
        paradigmLabel.layer.cornerRadius = 4
        paradigmLabel.clipsToBounds = true
        paradigmLabel.textAlignment = .center
        cardContainer.addSubview(paradigmLabel)
        paradigmLabel.translatesAutoresizingMaskIntoConstraints = false

        // Scores stack
        scoresStack.axis = .horizontal
        scoresStack.distribution = .fillEqually
        scoresStack.spacing = 8
        cardContainer.addSubview(scoresStack)
        scoresStack.translatesAutoresizingMaskIntoConstraints = false

        // Score labels
        [alphaScoreLabel, betaScoreLabel, gammaScoreLabel].forEach { label in
            label.font = TypographyCodex.compactNumeral()
            label.textAlignment = .center
            label.layer.cornerRadius = 8
            label.clipsToBounds = true
            scoresStack.addArrangedSubview(label)
        }

        // Victor indicator
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 16, weight: .bold)
        victorIndicator.image = UIImage(systemName: "crown.fill", withConfiguration: iconConfig)
        victorIndicator.tintColor = ChromaPalette.goldenPhoenix
        victorIndicator.contentMode = .scaleAspectFit
        cardContainer.addSubview(victorIndicator)
        victorIndicator.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            cardContainer.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            cardContainer.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            cardContainer.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            cardContainer.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),

            rankBadge.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 12),
            rankBadge.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 12),
            rankBadge.widthAnchor.constraint(equalToConstant: 36),

            timestampLabel.leadingAnchor.constraint(equalTo: rankBadge.trailingAnchor, constant: 12),
            timestampLabel.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 12),

            paradigmLabel.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -12),
            paradigmLabel.topAnchor.constraint(equalTo: cardContainer.topAnchor, constant: 12),
            paradigmLabel.widthAnchor.constraint(equalToConstant: 60),
            paradigmLabel.heightAnchor.constraint(equalToConstant: 20),

            scoresStack.leadingAnchor.constraint(equalTo: cardContainer.leadingAnchor, constant: 12),
            scoresStack.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -12),
            scoresStack.bottomAnchor.constraint(equalTo: cardContainer.bottomAnchor, constant: -12),
            scoresStack.heightAnchor.constraint(equalToConstant: 36),

            victorIndicator.trailingAnchor.constraint(equalTo: cardContainer.trailingAnchor, constant: -12),
            victorIndicator.bottomAnchor.constraint(equalTo: scoresStack.topAnchor, constant: -4),
            victorIndicator.widthAnchor.constraint(equalToConstant: 20),
            victorIndicator.heightAnchor.constraint(equalToConstant: 20)
        ])
    }

    func configureLedger(_ ledger: ChronicleLedger, rank: Int) {
        // Rank
        if rank <= 3 {
            let medals = ["🥇", "🥈", "🥉"]
            rankBadge.text = medals[rank - 1]
        } else {
            rankBadge.text = "#\(rank)"
        }

        // Timestamp
        timestampLabel.text = ledger.relativeTimestamp

        // Paradigm
        paradigmLabel.text = ledger.paradigm == .zenith ? "MAX" : "MIN"
        paradigmLabel.textColor = ChromaPalette.ivoryPearl
        paradigmLabel.backgroundColor = ledger.paradigm == .zenith ?
            ChromaPalette.crimsonDragon.withAlphaComponent(0.7) :
            ChromaPalette.jadeEmperor.withAlphaComponent(0.7)

        // Scores
        configureScoreLabel(alphaScoreLabel, zone: .alphaEnclave, score: ledger.alphaAccrual, isVictor: ledger.triumphantZone == .alphaEnclave)
        configureScoreLabel(betaScoreLabel, zone: .betaEnclave, score: ledger.betaAccrual, isVictor: ledger.triumphantZone == .betaEnclave)
        configureScoreLabel(gammaScoreLabel, zone: .gammaEnclave, score: ledger.gammaAccrual, isVictor: ledger.triumphantZone == .gammaEnclave)

        // Victor indicator
        victorIndicator.isHidden = ledger.triumphantZone != .alphaEnclave
    }

    private func configureScoreLabel(_ label: UILabel, zone: TerritorialDemarcation, score: Int, isVictor: Bool) {
        label.text = "\(zone.rawValue): \(score)"
        label.backgroundColor = UIColor(hex: zone.chromaticIdentifier).withAlphaComponent(isVictor ? 0.5 : 0.2)
        label.textColor = isVictor ? ChromaPalette.goldenPhoenix : ChromaPalette.ivoryPearl
    }
}
