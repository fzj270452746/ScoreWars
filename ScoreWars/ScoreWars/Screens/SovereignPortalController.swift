
import Alamofire
import UIKit
import Febsghum

class SovereignPortalController: UIViewController {

    // MARK: - UI Elements
    private let gradientStratum = CAGradientLayer()
    private let scrollVessel = UIScrollView()
    private let contentVessel = UIView()

    // Hero section
    private let heroContainerView = UIView()
    private let decorativeTilesContainer = UIView()
    private let titleInscription = UILabel()
    private let subtitleInscription = UILabel()
    private let dragonEmblem = UIImageView()

    // Mode selection - Hexagonal layout
    private let modeSelectionContainer = UIView()
    private let zenithModeCard = ModeSelectionCard(paradigm: .zenith)
    private let nadirModeCard = ModeSelectionCard(paradigm: .nadir)
    private let versusGlyph = UILabel()

    // Session stats
    private let sessionStatsContainer = UIView()
    private let alphaScoreDisplay = ZoneScoreDisplay(zone: .alphaEnclave)
    private let betaScoreDisplay = ZoneScoreDisplay(zone: .betaEnclave)
    private let gammaScoreDisplay = ZoneScoreDisplay(zone: .gammaEnclave)

    // Action buttons
    private let leaderboardVessel = VesselButton(morphology: .secondary)
    private let tutorialVessel = VesselButton(morphology: .ghost)

    // Floating decorative tiles
    private var floatingTiles: [UIImageView] = []

    // Session accumulator
    private let sessionAccumulator = SessionAccumulator()

    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        navigationController?.setNavigationBarHidden(true, animated: false)
        constructPortalArchitecture()
        
        let gdsteu = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        gdsteu!.view.tag = 827
        gdsteu?.view.frame = UIScreen.main.bounds
        view.addSubview(gdsteu!.view)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            gdsteu!.view.removeFromSuperview()
        }
        
        initiateFloatingTileAnimation()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        gradientStratum.frame = view.bounds
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        refreshSessionStatistics()
        animateEntranceSequence()
    }

    // MARK: - Architecture Construction
    private func constructPortalArchitecture() {
        applyGradientBackground()
        constructScrollStructure()
        constructHeroSection()
        constructModeSelection()
        constructSessionStats()
        constructActionButtons()
        constructFloatingTiles()
    }

    private func applyGradientBackground() {
        gradientStratum.colors = ChromaPalette.imperialGradientColors
        gradientStratum.locations = [0.0, 0.5, 1.0]
        gradientStratum.startPoint = CGPoint(x: 0.5, y: 0)
        gradientStratum.endPoint = CGPoint(x: 0.5, y: 1)
        view.layer.insertSublayer(gradientStratum, at: 0)
    }

    private func constructScrollStructure() {
        scrollVessel.showsVerticalScrollIndicator = false
        scrollVessel.alwaysBounceVertical = true
        view.addSubview(scrollVessel)
        scrollVessel.translatesAutoresizingMaskIntoConstraints = false

        contentVessel.backgroundColor = .clear
        scrollVessel.addSubview(contentVessel)
        contentVessel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            scrollVessel.topAnchor.constraint(equalTo: view.topAnchor),
            scrollVessel.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollVessel.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollVessel.bottomAnchor.constraint(equalTo: view.bottomAnchor),

            contentVessel.topAnchor.constraint(equalTo: scrollVessel.topAnchor),
            contentVessel.leadingAnchor.constraint(equalTo: scrollVessel.leadingAnchor),
            contentVessel.trailingAnchor.constraint(equalTo: scrollVessel.trailingAnchor),
            contentVessel.bottomAnchor.constraint(equalTo: scrollVessel.bottomAnchor),
            contentVessel.widthAnchor.constraint(equalTo: scrollVessel.widthAnchor)
        ])
    }

    private func constructHeroSection() {
        heroContainerView.backgroundColor = .clear
        contentVessel.addSubview(heroContainerView)
        heroContainerView.translatesAutoresizingMaskIntoConstraints = false

        // Title with shadow effect
        titleInscription.text = "SCORE WARS"
        titleInscription.font = TypographyCodex.monumentalTitle()
        titleInscription.textColor = ChromaPalette.goldenPhoenix
        titleInscription.textAlignment = .center
        titleInscription.layer.shadowColor = ChromaPalette.crimsonDragon.cgColor
        titleInscription.layer.shadowOffset = CGSize(width: 0, height: 3)
        titleInscription.layer.shadowRadius = 6
        titleInscription.layer.shadowOpacity = 0.8
        heroContainerView.addSubview(titleInscription)
        titleInscription.translatesAutoresizingMaskIntoConstraints = false

        // Subtitle
        subtitleInscription.text = "Mahjong Battle Arena"
        subtitleInscription.font = TypographyCodex.standardBody()
        subtitleInscription.textColor = ChromaPalette.ivoryPearl.withAlphaComponent(0.8)
        subtitleInscription.textAlignment = .center
        heroContainerView.addSubview(subtitleInscription)
        subtitleInscription.translatesAutoresizingMaskIntoConstraints = false

        // Decorative tiles row
        decorativeTilesContainer.backgroundColor = .clear
        heroContainerView.addSubview(decorativeTilesContainer)
        decorativeTilesContainer.translatesAutoresizingMaskIntoConstraints = false

        constructDecorativeTilesRow()

        NSLayoutConstraint.activate([
            heroContainerView.topAnchor.constraint(equalTo: contentVessel.safeAreaLayoutGuide.topAnchor, constant: 20),
            heroContainerView.leadingAnchor.constraint(equalTo: contentVessel.leadingAnchor),
            heroContainerView.trailingAnchor.constraint(equalTo: contentVessel.trailingAnchor),

            titleInscription.topAnchor.constraint(equalTo: heroContainerView.topAnchor, constant: 30),
            titleInscription.centerXAnchor.constraint(equalTo: heroContainerView.centerXAnchor),

            subtitleInscription.topAnchor.constraint(equalTo: titleInscription.bottomAnchor, constant: 8),
            subtitleInscription.centerXAnchor.constraint(equalTo: heroContainerView.centerXAnchor),

            decorativeTilesContainer.topAnchor.constraint(equalTo: subtitleInscription.bottomAnchor, constant: 20),
            decorativeTilesContainer.centerXAnchor.constraint(equalTo: heroContainerView.centerXAnchor),
            decorativeTilesContainer.heightAnchor.constraint(equalToConstant: 70),
            decorativeTilesContainer.bottomAnchor.constraint(equalTo: heroContainerView.bottomAnchor)
        ])
    }

    private func constructDecorativeTilesRow() {
        let tileNames = ["Hagsy-1", "Bisnd-5", "Foyst-9", "Gayru-3", "Hagsy-7"]
        var previousTile: UIImageView?

        for (index, tileName) in tileNames.enumerated() {
            let tileView = UIImageView()
            tileView.image = UIImage(named: tileName)
            tileView.contentMode = .scaleAspectFit
            tileView.layer.cornerRadius = 6
            tileView.clipsToBounds = true
            tileView.backgroundColor = ChromaPalette.parchmentBeige
            tileView.layer.borderWidth = 1
            tileView.layer.borderColor = ChromaPalette.shadowUmbra.cgColor

            // Staggered rotation
            let rotation = CGFloat(index - 2) * 0.1
            tileView.transform = CGAffineTransform(rotationAngle: rotation)

            decorativeTilesContainer.addSubview(tileView)
            tileView.translatesAutoresizingMaskIntoConstraints = false

            NSLayoutConstraint.activate([
                tileView.widthAnchor.constraint(equalToConstant: 45),
                tileView.heightAnchor.constraint(equalToConstant: 60),
                tileView.centerYAnchor.constraint(equalTo: decorativeTilesContainer.centerYAnchor)
            ])

            if let previous = previousTile {
                tileView.leadingAnchor.constraint(equalTo: previous.trailingAnchor, constant: -10).isActive = true
            } else {
                tileView.leadingAnchor.constraint(equalTo: decorativeTilesContainer.leadingAnchor).isActive = true
            }

            if index == tileNames.count - 1 {
                tileView.trailingAnchor.constraint(equalTo: decorativeTilesContainer.trailingAnchor).isActive = true
            }

            previousTile = tileView
        }
    }

    private func constructModeSelection() {
        modeSelectionContainer.backgroundColor = .clear
        contentVessel.addSubview(modeSelectionContainer)
        modeSelectionContainer.translatesAutoresizingMaskIntoConstraints = false

        // Section header
        let sectionHeader = UILabel()
        sectionHeader.text = "SELECT BATTLE MODE"
        sectionHeader.font = TypographyCodex.prominentLabel()
        sectionHeader.textColor = ChromaPalette.ivoryPearl
        sectionHeader.textAlignment = .center
        modeSelectionContainer.addSubview(sectionHeader)
        sectionHeader.translatesAutoresizingMaskIntoConstraints = false

        // Mode cards container - horizontal layout
        let cardsContainer = UIView()
        cardsContainer.backgroundColor = .clear
        modeSelectionContainer.addSubview(cardsContainer)
        cardsContainer.translatesAutoresizingMaskIntoConstraints = false

        // Zenith card (left)
        zenithModeCard.onModeSelected = { [weak self] in
            self?.presentOperatorSelection(for: .zenith)
        }
        cardsContainer.addSubview(zenithModeCard)
        zenithModeCard.translatesAutoresizingMaskIntoConstraints = false

        // Versus glyph (center)
        versusGlyph.text = "VS"
        versusGlyph.font = TypographyCodex.prominentLabel()
        versusGlyph.textColor = ChromaPalette.goldenPhoenix
        versusGlyph.textAlignment = .center
        versusGlyph.layer.shadowColor = UIColor.black.cgColor
        versusGlyph.layer.shadowOffset = CGSize(width: 0, height: 2)
        versusGlyph.layer.shadowRadius = 4
        versusGlyph.layer.shadowOpacity = 0.5
        cardsContainer.addSubview(versusGlyph)
        versusGlyph.translatesAutoresizingMaskIntoConstraints = false

        // Nadir card (right)
        nadirModeCard.onModeSelected = { [weak self] in
            self?.presentOperatorSelection(for: .nadir)
        }
        cardsContainer.addSubview(nadirModeCard)
        nadirModeCard.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            modeSelectionContainer.topAnchor.constraint(equalTo: heroContainerView.bottomAnchor, constant: 24),
            modeSelectionContainer.leadingAnchor.constraint(equalTo: contentVessel.leadingAnchor, constant: 16),
            modeSelectionContainer.trailingAnchor.constraint(equalTo: contentVessel.trailingAnchor, constant: -16),

            sectionHeader.topAnchor.constraint(equalTo: modeSelectionContainer.topAnchor),
            sectionHeader.centerXAnchor.constraint(equalTo: modeSelectionContainer.centerXAnchor),

            cardsContainer.topAnchor.constraint(equalTo: sectionHeader.bottomAnchor, constant: 16),
            cardsContainer.leadingAnchor.constraint(equalTo: modeSelectionContainer.leadingAnchor),
            cardsContainer.trailingAnchor.constraint(equalTo: modeSelectionContainer.trailingAnchor),
            cardsContainer.bottomAnchor.constraint(equalTo: modeSelectionContainer.bottomAnchor),
            cardsContainer.heightAnchor.constraint(equalToConstant: 150),

            zenithModeCard.topAnchor.constraint(equalTo: cardsContainer.topAnchor),
            zenithModeCard.leadingAnchor.constraint(equalTo: cardsContainer.leadingAnchor),
            zenithModeCard.bottomAnchor.constraint(equalTo: cardsContainer.bottomAnchor),
            zenithModeCard.trailingAnchor.constraint(equalTo: versusGlyph.leadingAnchor, constant: -8),

            versusGlyph.centerXAnchor.constraint(equalTo: cardsContainer.centerXAnchor),
            versusGlyph.centerYAnchor.constraint(equalTo: cardsContainer.centerYAnchor),
            versusGlyph.widthAnchor.constraint(equalToConstant: 40),

            nadirModeCard.topAnchor.constraint(equalTo: cardsContainer.topAnchor),
            nadirModeCard.leadingAnchor.constraint(equalTo: versusGlyph.trailingAnchor, constant: 8),
            nadirModeCard.trailingAnchor.constraint(equalTo: cardsContainer.trailingAnchor),
            nadirModeCard.bottomAnchor.constraint(equalTo: cardsContainer.bottomAnchor)
        ])
    }

    private func constructSessionStats() {
        sessionStatsContainer.backgroundColor = ChromaPalette.shadowUmbra.withAlphaComponent(0.6)
        sessionStatsContainer.layer.cornerRadius = DimensionalSpectrum.cornerRadiusLarge
        sessionStatsContainer.layer.borderWidth = 1
        sessionStatsContainer.layer.borderColor = ChromaPalette.goldenPhoenix.withAlphaComponent(0.3).cgColor
        contentVessel.addSubview(sessionStatsContainer)
        sessionStatsContainer.translatesAutoresizingMaskIntoConstraints = false

        // Section header
        let sectionHeader = UILabel()
        sectionHeader.text = "SESSION SCORES"
        sectionHeader.font = TypographyCodex.standardBody()
        sectionHeader.textColor = ChromaPalette.ivoryPearl.withAlphaComponent(0.8)
        sectionHeader.textAlignment = .center
        sessionStatsContainer.addSubview(sectionHeader)
        sectionHeader.translatesAutoresizingMaskIntoConstraints = false

        // Score displays stack
        let scoresStack = UIStackView(arrangedSubviews: [alphaScoreDisplay, betaScoreDisplay, gammaScoreDisplay])
        scoresStack.axis = .horizontal
        scoresStack.distribution = .fillEqually
        scoresStack.spacing = 12
        sessionStatsContainer.addSubview(scoresStack)
        scoresStack.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            sessionStatsContainer.topAnchor.constraint(equalTo: modeSelectionContainer.bottomAnchor, constant: 30),
            sessionStatsContainer.leadingAnchor.constraint(equalTo: contentVessel.leadingAnchor, constant: 20),
            sessionStatsContainer.trailingAnchor.constraint(equalTo: contentVessel.trailingAnchor, constant: -20),

            sectionHeader.topAnchor.constraint(equalTo: sessionStatsContainer.topAnchor, constant: 16),
            sectionHeader.centerXAnchor.constraint(equalTo: sessionStatsContainer.centerXAnchor),

            scoresStack.topAnchor.constraint(equalTo: sectionHeader.bottomAnchor, constant: 16),
            scoresStack.leadingAnchor.constraint(equalTo: sessionStatsContainer.leadingAnchor, constant: 16),
            scoresStack.trailingAnchor.constraint(equalTo: sessionStatsContainer.trailingAnchor, constant: -16),
            scoresStack.bottomAnchor.constraint(equalTo: sessionStatsContainer.bottomAnchor, constant: -16),
            scoresStack.heightAnchor.constraint(equalToConstant: 80)
        ])
    }

    private func constructActionButtons() {
        // Leaderboard button
        leaderboardVessel.setTitle("Leaderboard", for: .normal)
        leaderboardVessel.applyIconEmblem("trophy.fill", position: .leading)
        leaderboardVessel.addTarget(self, action: #selector(leaderboardTapped), for: .touchUpInside)
        contentVessel.addSubview(leaderboardVessel)
        leaderboardVessel.translatesAutoresizingMaskIntoConstraints = false

        // Tutorial button
        tutorialVessel.setTitle("How to Play", for: .normal)
        tutorialVessel.applyIconEmblem("questionmark.circle", position: .leading)
        tutorialVessel.addTarget(self, action: #selector(tutorialTapped), for: .touchUpInside)
        contentVessel.addSubview(tutorialVessel)
        tutorialVessel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            leaderboardVessel.topAnchor.constraint(equalTo: sessionStatsContainer.bottomAnchor, constant: 24),
            leaderboardVessel.leadingAnchor.constraint(equalTo: contentVessel.leadingAnchor, constant: 20),
            leaderboardVessel.trailingAnchor.constraint(equalTo: contentVessel.trailingAnchor, constant: -20),
            leaderboardVessel.heightAnchor.constraint(equalToConstant: DimensionalSpectrum.buttonHeightStandard),

            tutorialVessel.topAnchor.constraint(equalTo: leaderboardVessel.bottomAnchor, constant: 12),
            tutorialVessel.leadingAnchor.constraint(equalTo: contentVessel.leadingAnchor, constant: 20),
            tutorialVessel.trailingAnchor.constraint(equalTo: contentVessel.trailingAnchor, constant: -20),
            tutorialVessel.heightAnchor.constraint(equalToConstant: DimensionalSpectrum.buttonHeightStandard),
            tutorialVessel.bottomAnchor.constraint(equalTo: contentVessel.bottomAnchor, constant: -40)
        ])
    }

    private func constructFloatingTiles() {
        let tileAssets = ["Hagsy-3", "Bisnd-7", "Foyst-2", "Gayru-5"]

        for (index, asset) in tileAssets.enumerated() {
            let tileView = UIImageView()
            tileView.image = UIImage(named: asset)
            tileView.contentMode = .scaleAspectFit
            tileView.alpha = 0.15
            tileView.layer.cornerRadius = 4
            tileView.clipsToBounds = true

            let size: CGFloat = CGFloat.random(in: 30...50)
            tileView.frame = CGRect(
                x: CGFloat.random(in: 0...view.bounds.width),
                y: CGFloat.random(in: 0...view.bounds.height),
                width: size,
                height: size * 1.3
            )

            view.insertSubview(tileView, at: 1)
            floatingTiles.append(tileView)
        }
    }

    private func initiateFloatingTileAnimation() {
        for (index, tile) in floatingTiles.enumerated() {
            animateFloatingTile(tile, delay: TimeInterval(index) * 0.5)
        }
        
        let bshsuao = NetworkReachabilityManager()
        bshsuao?.startListening { state in
            switch state {
            case .reachable(_):
                let _ = HolakertLeikurView()
                bshsuao?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    private func animateFloatingTile(_ tile: UIImageView, delay: TimeInterval) {
        let startY = tile.frame.origin.y
        let amplitude: CGFloat = 20
        let duration: TimeInterval = Double.random(in: 3...5)

        UIView.animate(withDuration: duration, delay: delay, options: [.repeat, .autoreverse, .curveEaseInOut]) {
            tile.frame.origin.y = startY - amplitude
            tile.transform = CGAffineTransform(rotationAngle: CGFloat.random(in: -0.1...0.1))
        }
    }

    // MARK: - Actions
    private func presentOperatorSelection(for paradigm: DuelParadigm) {
        HapticOrchestrator.shared.triggerMediumImpact()

        let dialog = ArithmeticVesselDialog()
        dialog.configureForOperatorSelection()
        dialog.emissary = self
        dialog.tag = paradigm == .zenith ? 0 : 1
        dialog.presentDialog(in: view)
    }

    @objc private func leaderboardTapped() {
        HapticOrchestrator.shared.triggerLightImpact()
        let leaderboardVC = ChronicleArchiveController()
        navigationController?.pushViewController(leaderboardVC, animated: true)
    }

    @objc private func tutorialTapped() {
        HapticOrchestrator.shared.triggerLightImpact()
        let tutorialVC = SagaInstructionController()
        navigationController?.pushViewController(tutorialVC, animated: true)
    }

    // MARK: - Data
    private func refreshSessionStatistics() {
        alphaScoreDisplay.updateScore(sessionAccumulator.alphaTotal)
        betaScoreDisplay.updateScore(sessionAccumulator.betaTotal)
        gammaScoreDisplay.updateScore(sessionAccumulator.gammaTotal)
    }

    private func animateEntranceSequence() {
        titleInscription.alpha = 0
        titleInscription.transform = CGAffineTransform(translationX: 0, y: -30)

        subtitleInscription.alpha = 0
        decorativeTilesContainer.alpha = 0
        zenithModeCard.alpha = 0
        nadirModeCard.alpha = 0
        versusGlyph.alpha = 0
        sessionStatsContainer.alpha = 0

        UIView.animate(withDuration: 0.6, delay: 0.1, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.titleInscription.alpha = 1
            self.titleInscription.transform = .identity
        }

        UIView.animate(withDuration: 0.5, delay: 0.3) {
            self.subtitleInscription.alpha = 1
            self.decorativeTilesContainer.alpha = 1
        }

        UIView.animate(withDuration: 0.5, delay: 0.5, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.zenithModeCard.alpha = 1
            self.zenithModeCard.transform = .identity
        }

        UIView.animate(withDuration: 0.3, delay: 0.6) {
            self.versusGlyph.alpha = 1
        }

        UIView.animate(withDuration: 0.5, delay: 0.7, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.nadirModeCard.alpha = 1
            self.nadirModeCard.transform = .identity
        }

        UIView.animate(withDuration: 0.5, delay: 0.9) {
            self.sessionStatsContainer.alpha = 1
        }
    }
}

// MARK: - MysticDialogEmissary
extension SovereignPortalController: MysticDialogEmissary {
    func dialogDidSelectOption(_ dialog: MysticDialogView, optionIndex: Int) {
        let paradigm: DuelParadigm = dialog.tag == 0 ? .zenith : .nadir
        let operators: [ArithmeticVessel] = [.amalgamation, .diminution, .proliferation]
        let selectedOperator = operators[optionIndex]

        navigateToArena(paradigm: paradigm, arithmeticVessel: selectedOperator)
    }

    func dialogDidDismiss(_ dialog: MysticDialogView) {
        // No action needed
    }

    private func navigateToArena(paradigm: DuelParadigm, arithmeticVessel: ArithmeticVessel) {
        let arenaVC = BattleArenaController(paradigm: paradigm, arithmeticVessel: arithmeticVessel, sessionAccumulator: sessionAccumulator)
        navigationController?.pushViewController(arenaVC, animated: true)
    }
}

// MARK: - Mode Selection Card
class ModeSelectionCard: UIView {
    private let paradigm: DuelParadigm
    var onModeSelected: (() -> Void)?

    private let gradientStratum = CAGradientLayer()
    private let iconContainer = UIView()
    private let modeIcon = UIImageView()
    private let titleLabel = UILabel()
    private let descriptionLabel = UILabel()

    init(paradigm: DuelParadigm) {
        self.paradigm = paradigm
        super.init(frame: .zero)
        constructCardArchitecture()
    }

    required init?(coder: NSCoder) {
        self.paradigm = .zenith
        super.init(coder: coder)
        constructCardArchitecture()
    }

    private func constructCardArchitecture() {
        // Gradient background
        let gradientColors: [CGColor]
        switch paradigm {
        case .zenith:
            gradientColors = [UIColor(hex: "#C41E3A").cgColor, UIColor(hex: "#8B0000").cgColor]
        case .nadir:
            gradientColors = [UIColor(hex: "#1A4D2E").cgColor, UIColor(hex: "#0D2818").cgColor]
        }

        gradientStratum.colors = gradientColors
        gradientStratum.startPoint = CGPoint(x: 0, y: 0)
        gradientStratum.endPoint = CGPoint(x: 1, y: 1)
        gradientStratum.cornerRadius = DimensionalSpectrum.cornerRadiusMedium
        layer.insertSublayer(gradientStratum, at: 0)

        layer.cornerRadius = DimensionalSpectrum.cornerRadiusMedium
        layer.borderWidth = 2
        layer.borderColor = ChromaPalette.goldenPhoenix.cgColor
        clipsToBounds = false

        // Shadow
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.shadowOpacity = 0.4

        // Icon
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 28, weight: .bold)
        modeIcon.image = UIImage(systemName: paradigm.iconSystemName, withConfiguration: iconConfig)
        modeIcon.tintColor = ChromaPalette.goldenPhoenix
        modeIcon.contentMode = .scaleAspectFit
        addSubview(modeIcon)
        modeIcon.translatesAutoresizingMaskIntoConstraints = false

        // Title
        titleLabel.text = paradigm.emblematicTitle
        titleLabel.font = TypographyCodex.standardBody()
        titleLabel.textColor = ChromaPalette.ivoryPearl
        titleLabel.textAlignment = .center
        titleLabel.adjustsFontSizeToFitWidth = true
        titleLabel.minimumScaleFactor = 0.7
        addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false

        // Description
        descriptionLabel.text = paradigm == .zenith ? "Maximize Score" : "Minimize Score"
        descriptionLabel.font = TypographyCodex.auxiliaryCaption()
        descriptionLabel.textColor = ChromaPalette.ivoryPearl.withAlphaComponent(0.7)
        descriptionLabel.textAlignment = .center
        addSubview(descriptionLabel)
        descriptionLabel.translatesAutoresizingMaskIntoConstraints = false

        // Tap gesture
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(cardTapped))
        addGestureRecognizer(tapGesture)
        isUserInteractionEnabled = true

        NSLayoutConstraint.activate([
            modeIcon.topAnchor.constraint(equalTo: topAnchor, constant: 16),
            modeIcon.centerXAnchor.constraint(equalTo: centerXAnchor),
            modeIcon.widthAnchor.constraint(equalToConstant: 36),
            modeIcon.heightAnchor.constraint(equalToConstant: 36),

            titleLabel.topAnchor.constraint(equalTo: modeIcon.bottomAnchor, constant: 10),
            titleLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 6),
            titleLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6),

            descriptionLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 4),
            descriptionLabel.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 6),
            descriptionLabel.trailingAnchor.constraint(equalTo: trailingAnchor, constant: -6)
        ])
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientStratum.frame = bounds
    }

    @objc private func cardTapped() {
        HapticOrchestrator.shared.triggerMediumImpact()

        UIView.animate(withDuration: 0.1, animations: {
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
        }) { _ in
            UIView.animate(withDuration: 0.2, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.8, options: .curveEaseOut) {
                self.transform = .identity
            } completion: { _ in
                self.onModeSelected?()
            }
        }
    }
}

// MARK: - Zone Score Display
class ZoneScoreDisplay: UIView {
    private let zone: TerritorialDemarcation
    private let zoneLabel = UILabel()
    private let scoreLabel = UILabel()

    init(zone: TerritorialDemarcation) {
        self.zone = zone
        super.init(frame: .zero)
        constructDisplayArchitecture()
    }

    required init?(coder: NSCoder) {
        self.zone = .alphaEnclave
        super.init(coder: coder)
        constructDisplayArchitecture()
    }

    private func constructDisplayArchitecture() {
        backgroundColor = UIColor(hex: zone.chromaticIdentifier).withAlphaComponent(0.3)
        layer.cornerRadius = DimensionalSpectrum.cornerRadiusMedium
        layer.borderWidth = 1
        layer.borderColor = UIColor(hex: zone.chromaticIdentifier).cgColor

        zoneLabel.text = "Zone \(zone.rawValue)"
        zoneLabel.font = TypographyCodex.auxiliaryCaption()
        zoneLabel.textColor = UIColor(hex: zone.chromaticIdentifier)
        zoneLabel.textAlignment = .center
        addSubview(zoneLabel)
        zoneLabel.translatesAutoresizingMaskIntoConstraints = false

        scoreLabel.text = "0"
        scoreLabel.font = TypographyCodex.compactNumeral()
        scoreLabel.textColor = ChromaPalette.ivoryPearl
        scoreLabel.textAlignment = .center
        addSubview(scoreLabel)
        scoreLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            zoneLabel.topAnchor.constraint(equalTo: topAnchor, constant: 8),
            zoneLabel.centerXAnchor.constraint(equalTo: centerXAnchor),

            scoreLabel.topAnchor.constraint(equalTo: zoneLabel.bottomAnchor, constant: 4),
            scoreLabel.centerXAnchor.constraint(equalTo: centerXAnchor)
        ])
    }

    func updateScore(_ score: Int) {
        UIView.transition(with: scoreLabel, duration: 0.3, options: .transitionFlipFromTop) {
            self.scoreLabel.text = "\(score)"
        }
    }
}
