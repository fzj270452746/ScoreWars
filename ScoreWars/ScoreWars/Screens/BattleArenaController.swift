//
//  BattleArenaController.swift
//  ScoreWars
//
//  Main game arena screen
//

import UIKit

// MARK: - Battle Arena Controller
class BattleArenaController: UIViewController {

    // MARK: - Properties
    private let paradigm: DuelParadigm
    private let arithmeticVessel: ArithmeticVessel
    private let sessionAccumulator: SessionAccumulator
    private var skirmishState: SkirmishConstellation

    // MARK: - UI Elements
    private let gradientStratum = CAGradientLayer()
    private let headerContainer = UIView()
    private let backVessel = CircularVesselButton(diameter: 44)
    private let modeIndicator = UILabel()
    private let operatorIndicator = UILabel()
    private let roundIndicator = UILabel()

    // Zone views
    private let zonesContainer = UIView()
    private let alphaZoneView: TerritorialZoneView
    private let betaZoneView: TerritorialZoneView
    private let gammaZoneView: TerritorialZoneView

    // Tile selection area
    private let selectionContainer = UIView()
    private let selectionHeader = UILabel()
    private let tilesGridContainer = UIView()
    private var tileViews: [CeramicShardView] = []

    // Status display
    private let statusContainer = UIView()
    private let statusLabel = UILabel()
    private let progressIndicator = UILabel()

    // Cumulative score display
    private let cumulativeScoreContainer = UIView()
    private let cumulativeAlphaLabel = UILabel()
    private let cumulativeBetaLabel = UILabel()
    private let cumulativeGammaLabel = UILabel()

    private var selectedTileCount = 0
    private let maxSelections = 3

    // MARK: - Initialization
    init(paradigm: DuelParadigm, arithmeticVessel: ArithmeticVessel, sessionAccumulator: SessionAccumulator) {
        self.paradigm = paradigm
        self.arithmeticVessel = arithmeticVessel
        self.sessionAccumulator = sessionAccumulator
        self.skirmishState = SkirmishConstellation(paradigm: paradigm, arithmeticVessel: arithmeticVessel)
        self.alphaZoneView = TerritorialZoneView(demarcation: .alphaEnclave)
        self.betaZoneView = TerritorialZoneView(demarcation: .betaEnclave)
        self.gammaZoneView = TerritorialZoneView(demarcation: .gammaEnclave)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: false)
        constructArenaArchitecture()
        initializeGameState()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientStratum.frame = view.bounds
    }

    // MARK: - Architecture Construction
    private func constructArenaArchitecture() {
        applyGradientBackground()
        constructHeader()
        constructZonesSection()
        constructSelectionArea()
        constructStatusArea()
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

        // Mode indicator
        modeIndicator.text = paradigm.emblematicTitle
        modeIndicator.font = TypographyCodex.standardBody()
        modeIndicator.textColor = paradigm == .zenith ? ChromaPalette.alphaZoneCrimson : ChromaPalette.gammaZoneEmerald
        modeIndicator.textAlignment = .center
        headerContainer.addSubview(modeIndicator)
        modeIndicator.translatesAutoresizingMaskIntoConstraints = false

        // Operator indicator
        operatorIndicator.text = "\(arithmeticVessel.symbolicGlyph) \(arithmeticVessel.rawValue)"
        operatorIndicator.font = TypographyCodex.auxiliaryCaption()
        operatorIndicator.textColor = ChromaPalette.goldenPhoenix
        operatorIndicator.textAlignment = .center
        headerContainer.addSubview(operatorIndicator)
        operatorIndicator.translatesAutoresizingMaskIntoConstraints = false

        // Round indicator
        roundIndicator.text = "Round \(sessionAccumulator.roundsPlayed + 1)"
        roundIndicator.font = TypographyCodex.auxiliaryCaption()
        roundIndicator.textColor = ChromaPalette.ivoryPearl.withAlphaComponent(0.7)
        roundIndicator.textAlignment = .right
        headerContainer.addSubview(roundIndicator)
        roundIndicator.translatesAutoresizingMaskIntoConstraints = false

        // Cumulative score container in header
        cumulativeScoreContainer.backgroundColor = ChromaPalette.obsidianNight.withAlphaComponent(0.5)
        cumulativeScoreContainer.layer.cornerRadius = DimensionalSpectrum.cornerRadiusSmall
        headerContainer.addSubview(cumulativeScoreContainer)
        cumulativeScoreContainer.translatesAutoresizingMaskIntoConstraints = false

        // Score labels stack
        let scoresStack = UIStackView()
        scoresStack.axis = .horizontal
        scoresStack.distribution = .fillEqually
        scoresStack.spacing = 4
        cumulativeScoreContainer.addSubview(scoresStack)
        scoresStack.translatesAutoresizingMaskIntoConstraints = false

        // Configure cumulative labels
        configureCumulativeLabel(cumulativeAlphaLabel, zone: .alphaEnclave)
        configureCumulativeLabel(cumulativeBetaLabel, zone: .betaEnclave)
        configureCumulativeLabel(cumulativeGammaLabel, zone: .gammaEnclave)

        scoresStack.addArrangedSubview(cumulativeAlphaLabel)
        scoresStack.addArrangedSubview(cumulativeBetaLabel)
        scoresStack.addArrangedSubview(cumulativeGammaLabel)

        NSLayoutConstraint.activate([
            headerContainer.topAnchor.constraint(equalTo: view.topAnchor),
            headerContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            headerContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            headerContainer.heightAnchor.constraint(equalToConstant: 130),

            backVessel.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor, constant: 12),
            backVessel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 4),
            backVessel.widthAnchor.constraint(equalToConstant: 36),
            backVessel.heightAnchor.constraint(equalToConstant: 36),

            modeIndicator.centerXAnchor.constraint(equalTo: headerContainer.centerXAnchor),
            modeIndicator.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 4),

            operatorIndicator.centerXAnchor.constraint(equalTo: headerContainer.centerXAnchor),
            operatorIndicator.topAnchor.constraint(equalTo: modeIndicator.bottomAnchor, constant: 2),

            roundIndicator.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor, constant: -12),
            roundIndicator.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 8),

            cumulativeScoreContainer.leadingAnchor.constraint(equalTo: headerContainer.leadingAnchor, constant: 12),
            cumulativeScoreContainer.trailingAnchor.constraint(equalTo: headerContainer.trailingAnchor, constant: -12),
            cumulativeScoreContainer.topAnchor.constraint(equalTo: operatorIndicator.bottomAnchor, constant: 8),
            cumulativeScoreContainer.heightAnchor.constraint(equalToConstant: 28),

            scoresStack.topAnchor.constraint(equalTo: cumulativeScoreContainer.topAnchor, constant: 4),
            scoresStack.leadingAnchor.constraint(equalTo: cumulativeScoreContainer.leadingAnchor, constant: 8),
            scoresStack.trailingAnchor.constraint(equalTo: cumulativeScoreContainer.trailingAnchor, constant: -8),
            scoresStack.bottomAnchor.constraint(equalTo: cumulativeScoreContainer.bottomAnchor, constant: -4)
        ])

        updateCumulativeScoreDisplay()
    }

    private func configureCumulativeLabel(_ label: UILabel, zone: TerritorialDemarcation) {
        label.font = UIFont.monospacedDigitSystemFont(ofSize: 14, weight: .bold)
        label.textColor = UIColor(hex: zone.chromaticIdentifier)
        label.textAlignment = .center
        label.text = "\(zone.rawValue): 0"
    }

    private func updateCumulativeScoreDisplay() {
        cumulativeAlphaLabel.text = "A: \(sessionAccumulator.alphaTotal)"
        cumulativeBetaLabel.text = "B: \(sessionAccumulator.betaTotal)"
        cumulativeGammaLabel.text = "C: \(sessionAccumulator.gammaTotal)"
    }

    private func constructZonesSection() {
        zonesContainer.backgroundColor = .clear
        view.addSubview(zonesContainer)
        zonesContainer.translatesAutoresizingMaskIntoConstraints = false

        // Zones stack
        let zonesStack = UIStackView(arrangedSubviews: [alphaZoneView, betaZoneView, gammaZoneView])
        zonesStack.axis = .vertical
        zonesStack.distribution = .fillEqually
        zonesStack.spacing = 8
        zonesContainer.addSubview(zonesStack)
        zonesStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            zonesContainer.topAnchor.constraint(equalTo: headerContainer.bottomAnchor, constant: 8),
            zonesContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            zonesContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            zonesContainer.heightAnchor.constraint(equalTo: view.heightAnchor, multiplier: 0.36),

            zonesStack.topAnchor.constraint(equalTo: zonesContainer.topAnchor),
            zonesStack.leadingAnchor.constraint(equalTo: zonesContainer.leadingAnchor),
            zonesStack.trailingAnchor.constraint(equalTo: zonesContainer.trailingAnchor),
            zonesStack.bottomAnchor.constraint(equalTo: zonesContainer.bottomAnchor)
        ])
    }

    private func constructSelectionArea() {
        selectionContainer.backgroundColor = ChromaPalette.shadowUmbra.withAlphaComponent(0.6)
        selectionContainer.layer.cornerRadius = DimensionalSpectrum.cornerRadiusMedium
        selectionContainer.layer.borderWidth = 1
        selectionContainer.layer.borderColor = ChromaPalette.goldenPhoenix.withAlphaComponent(0.3).cgColor
        view.addSubview(selectionContainer)
        selectionContainer.translatesAutoresizingMaskIntoConstraints = false

        // Selection header
        selectionHeader.text = "Select 3 Tiles"
        selectionHeader.font = TypographyCodex.auxiliaryCaption()
        selectionHeader.textColor = ChromaPalette.ivoryPearl
        selectionHeader.textAlignment = .center
        selectionContainer.addSubview(selectionHeader)
        selectionHeader.translatesAutoresizingMaskIntoConstraints = false

        // Tiles grid
        tilesGridContainer.backgroundColor = .clear
        selectionContainer.addSubview(tilesGridContainer)
        tilesGridContainer.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            selectionContainer.topAnchor.constraint(equalTo: zonesContainer.bottomAnchor, constant: 8),
            selectionContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            selectionContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),

            selectionHeader.topAnchor.constraint(equalTo: selectionContainer.topAnchor, constant: 10),
            selectionHeader.centerXAnchor.constraint(equalTo: selectionContainer.centerXAnchor),

            tilesGridContainer.topAnchor.constraint(equalTo: selectionHeader.bottomAnchor, constant: 8),
            tilesGridContainer.leadingAnchor.constraint(equalTo: selectionContainer.leadingAnchor, constant: 4),
            tilesGridContainer.trailingAnchor.constraint(equalTo: selectionContainer.trailingAnchor, constant: -4),
            tilesGridContainer.bottomAnchor.constraint(equalTo: selectionContainer.bottomAnchor, constant: -10),
            tilesGridContainer.heightAnchor.constraint(equalToConstant: 160)
        ])
    }

    private func constructStatusArea() {
        statusContainer.backgroundColor = .clear
        view.addSubview(statusContainer)
        statusContainer.translatesAutoresizingMaskIntoConstraints = false

        statusLabel.text = paradigm.strategyGuidance
        statusLabel.font = TypographyCodex.auxiliaryCaption()
        statusLabel.textColor = ChromaPalette.ivoryPearl.withAlphaComponent(0.8)
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 1
        statusContainer.addSubview(statusLabel)
        statusLabel.translatesAutoresizingMaskIntoConstraints = false

        progressIndicator.text = "0/3 selected"
        progressIndicator.font = TypographyCodex.auxiliaryCaption()
        progressIndicator.textColor = ChromaPalette.goldenPhoenix
        progressIndicator.textAlignment = .center
        statusContainer.addSubview(progressIndicator)
        progressIndicator.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            statusContainer.topAnchor.constraint(equalTo: selectionContainer.bottomAnchor, constant: 8),
            statusContainer.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 12),
            statusContainer.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -12),
            statusContainer.bottomAnchor.constraint(lessThanOrEqualTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -8),

            progressIndicator.topAnchor.constraint(equalTo: statusContainer.topAnchor),
            progressIndicator.centerXAnchor.constraint(equalTo: statusContainer.centerXAnchor),

            statusLabel.topAnchor.constraint(equalTo: progressIndicator.bottomAnchor, constant: 2),
            statusLabel.leadingAnchor.constraint(equalTo: statusContainer.leadingAnchor),
            statusLabel.trailingAnchor.constraint(equalTo: statusContainer.trailingAnchor),
            statusLabel.bottomAnchor.constraint(equalTo: statusContainer.bottomAnchor)
        ])
    }

    // MARK: - Game Logic
    private func initializeGameState() {
        skirmishState = SkirmishConstellation(paradigm: paradigm, arithmeticVessel: arithmeticVessel)
        selectedTileCount = 0
        updateProgressDisplay()
        populateTileGrid()
        clearAllZones()
    }

    private func populateTileGrid() {
        // Clear existing tiles
        tileViews.forEach { $0.removeFromSuperview() }
        tileViews.removeAll()

        // Create grid layout - smaller tiles for compact display
        let tileWidth: CGFloat = 52
        let tileHeight: CGFloat = 68
        let spacing: CGFloat = 6
        let columns = 5

        let totalWidth = CGFloat(columns) * tileWidth + CGFloat(columns - 1) * spacing
        let startX = (tilesGridContainer.bounds.width - totalWidth) / 2

        for (index, shard) in skirmishState.availableTrove.prefix(9).enumerated() {
            let row = index / columns
            let col = index % columns

            let xOffset = startX + CGFloat(col) * (tileWidth + spacing)
            let yOffset = CGFloat(row) * (tileHeight + spacing) + 4

            // Adjust for last row center alignment
            var adjustedX = xOffset
            if row == 1 && skirmishState.availableTrove.prefix(9).count > columns {
                let lastRowCount = min(skirmishState.availableTrove.prefix(9).count - columns, columns)
                let lastRowWidth = CGFloat(lastRowCount) * tileWidth + CGFloat(lastRowCount - 1) * spacing
                let lastRowStartX = (tilesGridContainer.bounds.width - lastRowWidth) / 2
                adjustedX = lastRowStartX + CGFloat(col) * (tileWidth + spacing)
            }

            let shardView = CeramicShardView(frame: CGRect(x: adjustedX, y: yOffset, width: tileWidth, height: tileHeight))
            shardView.configureShard(shard, mode: .concealed)
            shardView.emissary = self
            tilesGridContainer.addSubview(shardView)
            tileViews.append(shardView)

            // Animate entrance
            shardView.animateEntrance(delay: Double(index) * 0.05)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        // Re-layout tiles after view appears
        layoutTilesInGrid()
    }

    private func layoutTilesInGrid() {
        let tileWidth: CGFloat = 52
        let tileHeight: CGFloat = 68
        let spacing: CGFloat = 6
        let columns = 5

        let totalWidth = CGFloat(columns) * tileWidth + CGFloat(columns - 1) * spacing
        let startX = (tilesGridContainer.bounds.width - totalWidth) / 2

        for (index, shardView) in tileViews.enumerated() {
            let row = index / columns
            let col = index % columns

            var xOffset = startX + CGFloat(col) * (tileWidth + spacing)
            let yOffset = CGFloat(row) * (tileHeight + spacing) + 4

            // Adjust for last row center alignment (4 tiles in last row)
            if row == 1 {
                let lastRowCount = tileViews.count - columns
                let lastRowWidth = CGFloat(lastRowCount) * tileWidth + CGFloat(lastRowCount - 1) * spacing
                let lastRowStartX = (tilesGridContainer.bounds.width - lastRowWidth) / 2
                xOffset = lastRowStartX + CGFloat(col) * (tileWidth + spacing)
            }

            shardView.frame = CGRect(x: xOffset, y: yOffset, width: tileWidth, height: tileHeight)
        }
    }

    private func updateProgressDisplay() {
        progressIndicator.text = "\(selectedTileCount)/\(maxSelections) selected"
        selectionHeader.text = selectedTileCount < maxSelections ? "Select \(maxSelections - selectedTileCount) more tile\(maxSelections - selectedTileCount == 1 ? "" : "s")" : "Selection Complete!"

        if selectedTileCount == maxSelections {
            selectionHeader.textColor = ChromaPalette.goldenPhoenix
        } else {
            selectionHeader.textColor = ChromaPalette.ivoryPearl
        }
    }

    private func clearAllZones() {
        alphaZoneView.clearAllShards()
        betaZoneView.clearAllShards()
        gammaZoneView.clearAllShards()
    }

    private func processPlayerSelection(_ shardView: CeramicShardView) {
        guard let shard = shardView.ceramicShard,
              selectedTileCount < maxSelections else { return }

        // Add to player zone
        skirmishState.alphaAllocation.append(shard)
        selectedTileCount += 1

        // Create new shard view for zone
        let zoneShardView = CeramicShardView()
        zoneShardView.configureShard(shard, mode: .revealed)
        alphaZoneView.insertShardView(zoneShardView, animated: true)

        // Update zone aggregate
        let aggregate = skirmishState.computeZoneAggregate(for: .alphaEnclave)
        alphaZoneView.updateAggregate(aggregate, operator: arithmeticVessel)

        // Reveal and disable the selected tile
        shardView.transitionToRevealed(animated: true)
        shardView.isUserInteractionEnabled = false

        updateProgressDisplay()

        // Check if player selection is complete
        if selectedTileCount == maxSelections {
            skirmishState.isPlayerPhaseComplete = true
            initiateSystemDistribution()
        }
    }

    private func initiateSystemDistribution() {
        statusLabel.text = "Distributing remaining tiles..."

        // Get remaining tiles
        let selectedShards = Set(skirmishState.alphaAllocation)
        var remainingShards = skirmishState.availableTrove.filter { !selectedShards.contains($0) }
        remainingShards.shuffle()

        // Distribute to B and C zones
        let betaShards = Array(remainingShards.prefix(3))
        let gammaShards = Array(remainingShards.suffix(3))

        skirmishState.betaAllocation = betaShards
        skirmishState.gammaAllocation = gammaShards

        // Animate distribution
        animateSystemDistribution(betaShards: betaShards, gammaShards: gammaShards)
    }

    private func animateSystemDistribution(betaShards: [CeramicShard], gammaShards: [CeramicShard]) {
        let totalDelay = 0.3

        // Reveal remaining tiles and animate to zones
        var remainingTileViews = tileViews.filter { tileView in
            guard let shard = tileView.ceramicShard else { return false }
            return !skirmishState.alphaAllocation.contains(shard)
        }

        // Animate Beta zone
        for (index, shard) in betaShards.enumerated() {
            let delay = Double(index) * totalDelay

            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                let zoneShardView = CeramicShardView()
                zoneShardView.configureShard(shard, mode: .revealed)
                self.betaZoneView.insertShardView(zoneShardView, animated: true)

                let aggregate = self.skirmishState.computeZoneAggregate(for: .betaEnclave)
                self.betaZoneView.updateAggregate(aggregate, operator: self.arithmeticVessel)

                // Reveal corresponding tile in grid
                if let matchingView = remainingTileViews.first(where: { $0.ceramicShard == shard }) {
                    matchingView.transitionToRevealed(animated: true)
                    remainingTileViews.removeAll { $0 === matchingView }
                }
            }
        }

        // Animate Gamma zone
        for (index, shard) in gammaShards.enumerated() {
            let delay = Double(betaShards.count + index) * totalDelay

            DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                let zoneShardView = CeramicShardView()
                zoneShardView.configureShard(shard, mode: .revealed)
                self.gammaZoneView.insertShardView(zoneShardView, animated: true)

                let aggregate = self.skirmishState.computeZoneAggregate(for: .gammaEnclave)
                self.gammaZoneView.updateAggregate(aggregate, operator: self.arithmeticVessel)

                // Reveal corresponding tile in grid
                if let matchingView = remainingTileViews.first(where: { $0.ceramicShard == shard }) {
                    matchingView.transitionToRevealed(animated: true)
                    remainingTileViews.removeAll { $0 === matchingView }
                }
            }
        }

        // Finalize round after all animations
        let finalDelay = Double(betaShards.count + gammaShards.count) * totalDelay + 0.5
        DispatchQueue.main.asyncAfter(deadline: .now() + finalDelay) {
            self.finalizeRound()
        }
    }

    private func finalizeRound() {
        skirmishState.isDistributionComplete = true

        // Calculate results
        let hierarchy = skirmishState.determineVictorHierarchy()

        // Update session accumulator
        sessionAccumulator.incorporateRoundResult(hierarchy)

        // Update cumulative score display
        updateCumulativeScoreDisplay()

        // Highlight victor
        if let victor = hierarchy.first {
            switch victor.0 {
            case .alphaEnclave:
                alphaZoneView.highlightAsVictor()
                HapticOrchestrator.shared.triggerSuccessNotification()
            case .betaEnclave:
                betaZoneView.highlightAsVictor()
                HapticOrchestrator.shared.triggerWarningNotification()
            case .gammaEnclave:
                gammaZoneView.highlightAsVictor()
                HapticOrchestrator.shared.triggerWarningNotification()
            }
        }

        // Display points
        for (zone, _, points) in hierarchy {
            switch zone {
            case .alphaEnclave: alphaZoneView.displayFinalPoints(points)
            case .betaEnclave: betaZoneView.displayFinalPoints(points)
            case .gammaEnclave: gammaZoneView.displayFinalPoints(points)
            }
        }

        // Show result dialog after brief delay
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.presentRoundResult(hierarchy: hierarchy)
        }
    }

    private func presentRoundResult(hierarchy: [(TerritorialDemarcation, Int, Int)]) {
        let dialog = MysticDialogView()

        let playerRank = hierarchy.firstIndex(where: { $0.0 == .alphaEnclave }) ?? 2
        let title: String
        let message: String

        switch playerRank {
        case 0:
            title = "Victory!"
            message = "You achieved the \(paradigm == .zenith ? "highest" : "lowest") score!"
        case 1:
            title = "Second Place"
            message = "Close battle! You came in second."
        default:
            title = "Defeat"
            message = "Better luck next round!"
        }

        let options: [(String, VesselButtonMorphology)] = [
            ("Continue", .primary),
            ("Exit Session", .secondary)
        ]

        dialog.configureDialogContent(title: title, message: message, options: options)
        dialog.emissary = self
        dialog.presentDialog(in: view)
    }

    // MARK: - Actions
    @objc private func backTapped() {
        HapticOrchestrator.shared.triggerLightImpact()
        presentExitConfirmation()
    }

    private func presentExitConfirmation() {
        let dialog = MysticDialogView()
        dialog.configureDialogContent(
            title: "Exit Session?",
            message: "Your current session progress will be saved to the leaderboard.",
            options: [
                ("Save & Exit", .primary),
                ("Cancel", .ghost)
            ]
        )
        dialog.emissary = self
        dialog.tag = 100 // Tag to identify exit dialog
        dialog.presentDialog(in: view)
    }

    private func saveSessionAndExit() {
        // Only save to leaderboard if at least one round was completed
        if sessionAccumulator.roundsPlayed > 0 {
            let triumphantZone = sessionAccumulator.determineSessionVictor()
            let ledger = ChronicleLedger(
                paradigm: paradigm,
                alphaAccrual: sessionAccumulator.alphaTotal,
                betaAccrual: sessionAccumulator.betaTotal,
                gammaAccrual: sessionAccumulator.gammaTotal,
                triumphantZone: triumphantZone
            )

            ChronicleVault.shared.inscribeLedger(ledger)
        }

        // Reset accumulator for next session
        sessionAccumulator.resetAccumulator()

        // Navigate back
        navigationController?.popToRootViewController(animated: true)
    }

    private func startNewRound() {
        roundIndicator.text = "Round \(sessionAccumulator.roundsPlayed + 1)"
        initializeGameState()
    }
}

// MARK: - CeramicShardViewEmissary
extension BattleArenaController: CeramicShardViewEmissary {
    func shardWasSelected(_ shardView: CeramicShardView) {
        processPlayerSelection(shardView)
    }
}

// MARK: - MysticDialogEmissary
extension BattleArenaController: MysticDialogEmissary {
    func dialogDidSelectOption(_ dialog: MysticDialogView, optionIndex: Int) {
        if dialog.tag == 100 {
            // Exit confirmation dialog
            if optionIndex == 0 {
                saveSessionAndExit()
            }
        } else {
            // Round result dialog
            if optionIndex == 0 {
                startNewRound()
            } else {
                saveSessionAndExit()
            }
        }
    }

    func dialogDidDismiss(_ dialog: MysticDialogView) {
        // No action needed
    }
}
