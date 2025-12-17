//
//  SagaInstructionController.swift
//  ScoreWars
//
//  How to play / tutorial screen
//

import UIKit

// MARK: - Saga Instruction Controller (Tutorial)
class SagaInstructionController: UIViewController {

    // MARK: - UI Elements
    private let gradientStratum = CAGradientLayer()
    private let headerContainer = UIView()
    private let backVessel = CircularVesselButton(diameter: 44)
    private let titleInscription = UILabel()

    private let scrollVessel = UIScrollView()
    private let contentStack = UIStackView()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: false)
        constructInstructionArchitecture()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientStratum.frame = view.bounds
    }

    // MARK: - Architecture Construction
    private func constructInstructionArchitecture() {
        applyGradientBackground()
        constructHeader()
        constructScrollContent()
        populateInstructionSections()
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
        titleInscription.text = "HOW TO PLAY"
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

    private func constructScrollContent() {
        scrollVessel.showsVerticalScrollIndicator = false
        scrollVessel.alwaysBounceVertical = true
        view.addSubview(scrollVessel)
        scrollVessel.translatesAutoresizingMaskIntoConstraints = false

        contentStack.axis = .vertical
        contentStack.spacing = 20
        contentStack.alignment = .fill
        scrollVessel.addSubview(contentStack)
        contentStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollVessel.topAnchor.constraint(equalTo: headerContainer.bottomAnchor),
            scrollVessel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollVessel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollVessel.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentStack.topAnchor.constraint(equalTo: scrollVessel.topAnchor, constant: 20),
            contentStack.leadingAnchor.constraint(equalTo: scrollVessel.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollVessel.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollVessel.bottomAnchor, constant: -40),
            contentStack.widthAnchor.constraint(equalTo: scrollVessel.widthAnchor, constant: -40)
        ])
    }

    private func populateInstructionSections() {
        // Objective section
        let objectiveSection = createInstructionSection(
            icon: "target",
            title: "Objective",
            content: "Compete against two AI opponents (B & C zones) by strategically selecting mahjong tiles. Your goal is to achieve the best score in each round based on the game mode."
        )
        contentStack.addArrangedSubview(objectiveSection)

        // Game Modes section
        let modesSection = createInstructionSection(
            icon: "gamecontroller.fill",
            title: "Game Modes",
            content: """
            ZENITH MODE (Maximum)
            • Highest total score wins
            • 1st place: 10 points
            • 2nd place: 5 points
            • 3rd place: 0 points

            NADIR MODE (Minimum)
            • Lowest total score wins
            • Scoring is reversed
            """
        )
        contentStack.addArrangedSubview(modesSection)

        // Operators section
        let operatorsSection = createInstructionSection(
            icon: "function",
            title: "Operations",
            content: """
            Before each round, choose an arithmetic operation:

            + Addition: All tile values are summed
            − Subtraction: Values are subtracted sequentially
            × Multiplication: All values are multiplied together

            Choose wisely based on your game mode!
            """
        )
        contentStack.addArrangedSubview(operatorsSection)

        // Tiles section
        let tilesSection = createInstructionSection(
            icon: "square.grid.3x3.fill",
            title: "Tile Types",
            content: """
            Regular Tiles (Value 1-9):
            • (Dots) - Red tiles
            • (Characters) - Blue tiles
            • (Bamboo) - Green tiles

            Special Tiles:
            • 6 special tiles numbered 1-6
            • Always have a value of 0
            • Can be strategic in certain modes!
            """
        )
        contentStack.addArrangedSubview(tilesSection)

        // Gameplay section
        let gameplaySection = createInstructionSection(
            icon: "play.circle.fill",
            title: "How to Play",
            content: """
            1. Select a game mode (Zenith or Nadir)
            2. Choose your arithmetic operation
            3. Pick 3 tiles from the 9 face-down tiles
            4. Watch as remaining tiles are distributed to B & C zones
            5. Scores are calculated for all three zones
            6. Earn points based on your ranking
            7. Repeat rounds to accumulate total session score!
            """
        )
        contentStack.addArrangedSubview(gameplaySection)

        // Strategy Tips section
        let tipsSection = createInstructionSection(
            icon: "lightbulb.fill",
            title: "Strategy Tips",
            content: """
            • In Zenith mode with multiplication, high values are key
            • In Nadir mode, look for Gayru (0 value) tiles
            • With subtraction, order matters less than the actual values
            • Remember: You're competing blind against randomized opponents!
            """
        )
        contentStack.addArrangedSubview(tipsSection)

        // Leaderboard section
        let leaderboardSection = createInstructionSection(
            icon: "trophy.fill",
            title: "Leaderboard",
            content: """
            Your session scores are saved automatically when you exit.

            Track your progress:
            • Total games played
            • Win rate
            • Best scores
            • Compare Zenith vs Nadir performance
            """
        )
        contentStack.addArrangedSubview(leaderboardSection)
    }

    private func createInstructionSection(icon: String, title: String, content: String) -> UIView {
        let container = UIView()
        container.backgroundColor = ChromaPalette.shadowUmbra.withAlphaComponent(0.6)
        container.layer.cornerRadius = DimensionalSpectrum.cornerRadiusMedium
        container.layer.borderWidth = 1
        container.layer.borderColor = ChromaPalette.goldenPhoenix.withAlphaComponent(0.2).cgColor

        // Icon
        let iconView = UIImageView()
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 24, weight: .semibold)
        iconView.image = UIImage(systemName: icon, withConfiguration: iconConfig)
        iconView.tintColor = ChromaPalette.goldenPhoenix
        iconView.contentMode = .scaleAspectFit
        container.addSubview(iconView)
        iconView.translatesAutoresizingMaskIntoConstraints = false

        // Title
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = TypographyCodex.prominentLabel()
        titleLabel.textColor = ChromaPalette.ivoryPearl
        container.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        // Content
        let contentLabel = UILabel()
        contentLabel.text = content
        contentLabel.font = TypographyCodex.auxiliaryCaption()
        contentLabel.textColor = ChromaPalette.ivoryPearl.withAlphaComponent(0.8)
        contentLabel.numberOfLines = 0
        container.addSubview(contentLabel)
        contentLabel.translatesAutoresizingMaskIntoConstraints = false

        // Separator
        let separator = UIView()
        separator.backgroundColor = ChromaPalette.goldenPhoenix.withAlphaComponent(0.3)
        container.addSubview(separator)
        separator.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            iconView.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            iconView.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            iconView.widthAnchor.constraint(equalToConstant: 28),
            iconView.heightAnchor.constraint(equalToConstant: 28),

            titleLabel.leadingAnchor.constraint(equalTo: iconView.trailingAnchor, constant: 12),
            titleLabel.centerYAnchor.constraint(equalTo: iconView.centerYAnchor),
            titleLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),

            separator.topAnchor.constraint(equalTo: iconView.bottomAnchor, constant: 12),
            separator.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            separator.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            separator.heightAnchor.constraint(equalToConstant: 1),

            contentLabel.topAnchor.constraint(equalTo: separator.bottomAnchor, constant: 12),
            contentLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            contentLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            contentLabel.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16)
        ])

        return container
    }

    // MARK: - Actions
    @objc private func backTapped() {
        HapticOrchestrator.shared.triggerLightImpact()
        navigationController?.popViewController(animated: true)
    }
}
