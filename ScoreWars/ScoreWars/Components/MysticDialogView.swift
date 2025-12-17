//
//  MysticDialogView.swift
//  ScoreWars
//
//  Custom dialog/popup components
//

import UIKit

// MARK: - Mystic Dialog Delegate
protocol MysticDialogEmissary: AnyObject {
    func dialogDidSelectOption(_ dialog: MysticDialogView, optionIndex: Int)
    func dialogDidDismiss(_ dialog: MysticDialogView)
}

// MARK: - Mystic Dialog View
class MysticDialogView: UIView {
    weak var emissary: MysticDialogEmissary?

    private let obscurationVeil = UIView()
    private let contentVessel = UIView()
    private let titleInscription = UILabel()
    private let messageInscription = UILabel()
    private let optionsStack = UIStackView()
    private let headerOrnament = UIView()
    private let closeGlyph = CircularVesselButton(diameter: 36)

    private var optionButtons: [VesselButton] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        constructDialogArchitecture()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        constructDialogArchitecture()
    }

    private func constructDialogArchitecture() {
        // Obscuration veil (background overlay)
        obscurationVeil.backgroundColor = UIColor.black.withAlphaComponent(0.7)
        obscurationVeil.alpha = 0
        addSubview(obscurationVeil)
        obscurationVeil.translatesAutoresizingMaskIntoConstraints = false

        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(veilTapped))
        obscurationVeil.addGestureRecognizer(tapGesture)

        // Content vessel
        contentVessel.backgroundColor = ChromaPalette.shadowUmbra
        contentVessel.layer.cornerRadius = DimensionalSpectrum.cornerRadiusXLarge
        contentVessel.layer.borderWidth = 2
        contentVessel.layer.borderColor = ChromaPalette.goldenPhoenix.cgColor
        contentVessel.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        contentVessel.alpha = 0
        addSubview(contentVessel)
        contentVessel.translatesAutoresizingMaskIntoConstraints = false

        // Header ornament
        headerOrnament.backgroundColor = ChromaPalette.crimsonDragon
        headerOrnament.layer.cornerRadius = DimensionalSpectrum.cornerRadiusMedium
        headerOrnament.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        contentVessel.addSubview(headerOrnament)
        headerOrnament.translatesAutoresizingMaskIntoConstraints = false

        // Title inscription
        titleInscription.font = TypographyCodex.prominentLabel()
        titleInscription.textColor = ChromaPalette.goldenPhoenix
        titleInscription.textAlignment = .center
        titleInscription.numberOfLines = 0
        contentVessel.addSubview(titleInscription)
        titleInscription.translatesAutoresizingMaskIntoConstraints = false

        // Message inscription
        messageInscription.font = TypographyCodex.standardBody()
        messageInscription.textColor = ChromaPalette.ivoryPearl.withAlphaComponent(0.8)
        messageInscription.textAlignment = .center
        messageInscription.numberOfLines = 0
        contentVessel.addSubview(messageInscription)
        messageInscription.translatesAutoresizingMaskIntoConstraints = false

        // Options stack
        optionsStack.axis = .vertical
        optionsStack.spacing = 12
        optionsStack.distribution = .fillEqually
        contentVessel.addSubview(optionsStack)
        optionsStack.translatesAutoresizingMaskIntoConstraints = false

        // Close glyph
        closeGlyph.backgroundColor = ChromaPalette.shadowUmbra
        closeGlyph.layer.borderWidth = 2
        closeGlyph.layer.borderColor = ChromaPalette.goldenPhoenix.cgColor
        closeGlyph.embedIcon("xmark")
        closeGlyph.addTarget(self, action: #selector(closeTapped), for: .touchUpInside)
        contentVessel.addSubview(closeGlyph)
        closeGlyph.translatesAutoresizingMaskIntoConstraints = false

        applyConstraintMatrix()
    }

    private func applyConstraintMatrix() {
        NSLayoutConstraint.activate([
            obscurationVeil.topAnchor.constraint(equalTo: topAnchor),
            obscurationVeil.leadingAnchor.constraint(equalTo: leadingAnchor),
            obscurationVeil.trailingAnchor.constraint(equalTo: trailingAnchor),
            obscurationVeil.bottomAnchor.constraint(equalTo: bottomAnchor),

            contentVessel.centerXAnchor.constraint(equalTo: centerXAnchor),
            contentVessel.centerYAnchor.constraint(equalTo: centerYAnchor),
            contentVessel.widthAnchor.constraint(equalTo: widthAnchor, multiplier: 0.85),
            contentVessel.widthAnchor.constraint(lessThanOrEqualToConstant: 360),

            headerOrnament.topAnchor.constraint(equalTo: contentVessel.topAnchor),
            headerOrnament.leadingAnchor.constraint(equalTo: contentVessel.leadingAnchor),
            headerOrnament.trailingAnchor.constraint(equalTo: contentVessel.trailingAnchor),
            headerOrnament.heightAnchor.constraint(equalToConstant: 8),

            closeGlyph.topAnchor.constraint(equalTo: contentVessel.topAnchor, constant: 16),
            closeGlyph.trailingAnchor.constraint(equalTo: contentVessel.trailingAnchor, constant: -16),
            closeGlyph.widthAnchor.constraint(equalToConstant: 36),
            closeGlyph.heightAnchor.constraint(equalToConstant: 36),

            titleInscription.topAnchor.constraint(equalTo: headerOrnament.bottomAnchor, constant: 24),
            titleInscription.leadingAnchor.constraint(equalTo: contentVessel.leadingAnchor, constant: 24),
            titleInscription.trailingAnchor.constraint(equalTo: contentVessel.trailingAnchor, constant: -24),

            messageInscription.topAnchor.constraint(equalTo: titleInscription.bottomAnchor, constant: 12),
            messageInscription.leadingAnchor.constraint(equalTo: contentVessel.leadingAnchor, constant: 24),
            messageInscription.trailingAnchor.constraint(equalTo: contentVessel.trailingAnchor, constant: -24),

            optionsStack.topAnchor.constraint(equalTo: messageInscription.bottomAnchor, constant: 24),
            optionsStack.leadingAnchor.constraint(equalTo: contentVessel.leadingAnchor, constant: 24),
            optionsStack.trailingAnchor.constraint(equalTo: contentVessel.trailingAnchor, constant: -24),
            optionsStack.bottomAnchor.constraint(equalTo: contentVessel.bottomAnchor, constant: -24)
        ])
    }

    func configureDialogContent(title: String, message: String, options: [(String, VesselButtonMorphology)]) {
        titleInscription.text = title
        messageInscription.text = message

        // Clear existing options
        optionsStack.arrangedSubviews.forEach { $0.removeFromSuperview() }
        optionButtons.removeAll()

        // Add new options
        for (index, option) in options.enumerated() {
            let button = VesselButton(morphology: option.1)
            button.setTitle(option.0, for: .normal)
            button.tag = index
            button.addTarget(self, action: #selector(optionSelected(_:)), for: .touchUpInside)
            button.heightAnchor.constraint(equalToConstant: DimensionalSpectrum.buttonHeightStandard).isActive = true
            optionsStack.addArrangedSubview(button)
            optionButtons.append(button)
        }
    }

    @objc private func optionSelected(_ sender: UIButton) {
        HapticOrchestrator.shared.triggerSuccessNotification()
        emissary?.dialogDidSelectOption(self, optionIndex: sender.tag)
        dismissDialog()
    }

    @objc private func veilTapped() {
        emissary?.dialogDidDismiss(self)
        dismissDialog()
    }

    @objc private func closeTapped() {
        HapticOrchestrator.shared.triggerLightImpact()
        emissary?.dialogDidDismiss(self)
        dismissDialog()
    }

    func presentDialog(in parentView: UIView) {
        frame = parentView.bounds
        parentView.addSubview(self)

        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.8, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.obscurationVeil.alpha = 1
            self.contentVessel.alpha = 1
            self.contentVessel.transform = .identity
        }
    }

    func dismissDialog() {
        UIView.animate(withDuration: 0.2, animations: {
            self.obscurationVeil.alpha = 0
            self.contentVessel.alpha = 0
            self.contentVessel.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
        }) { _ in
            self.removeFromSuperview()
        }
    }
}

// MARK: - Operator Selection Dialog
class ArithmeticVesselDialog: MysticDialogView {
    var onOperatorSelected: ((ArithmeticVessel) -> Void)?

    func configureForOperatorSelection() {
        let options: [(String, VesselButtonMorphology)] = [
            ("+ Addition", .primary),
            ("− Subtraction", .secondary),
            ("× Multiplication", .accent)
        ]

        configureDialogContent(
            title: "Select Operation",
            message: "Choose the arithmetic operation for this round",
            options: options
        )
    }
}

// MARK: - Result Proclamation Dialog
class ResultProclamationDialog: MysticDialogView {
    private let resultStack = UIStackView()
    private var zoneLabels: [UILabel] = []

    func configureForResults(hierarchy: [(TerritorialDemarcation, Int, Int)], paradigm: DuelParadigm) {
        let title = hierarchy.first?.2 == 10 && hierarchy.first?.0 == .alphaEnclave ? "Victory!" : "Round Complete"
        let message = paradigm == .zenith ? "Highest scores win" : "Lowest scores win"

        configureDialogContent(title: title, message: message, options: [("Continue", .primary)])

        // Add zone results above the button
        insertResultsDisplay(hierarchy: hierarchy)
    }

    private func insertResultsDisplay(hierarchy: [(TerritorialDemarcation, Int, Int)]) {
        resultStack.axis = .vertical
        resultStack.spacing = 8
        resultStack.distribution = .fillEqually

        for (zone, score, points) in hierarchy {
            let rowStack = UIStackView()
            rowStack.axis = .horizontal
            rowStack.distribution = .fill
            rowStack.spacing = 8

            let zoneLabel = UILabel()
            zoneLabel.text = "Zone \(zone.rawValue)"
            zoneLabel.font = TypographyCodex.standardBody()
            zoneLabel.textColor = UIColor(hex: zone.chromaticIdentifier)

            let scoreLabel = UILabel()
            scoreLabel.text = "Score: \(score)"
            scoreLabel.font = TypographyCodex.standardBody()
            scoreLabel.textColor = ChromaPalette.ivoryPearl

            let pointsLabel = UILabel()
            pointsLabel.text = "+\(points) pts"
            pointsLabel.font = TypographyCodex.standardBody()
            pointsLabel.textColor = ChromaPalette.goldenPhoenix
            pointsLabel.textAlignment = .right

            rowStack.addArrangedSubview(zoneLabel)
            rowStack.addArrangedSubview(scoreLabel)
            rowStack.addArrangedSubview(pointsLabel)

            resultStack.addArrangedSubview(rowStack)
        }
    }
}
