//
//  VesselButton.swift
//  ScoreWars
//
//  Custom button components with Mahjong theme
//

import UIKit

// MARK: - Vessel Button Style
enum VesselButtonMorphology {
    case primary
    case secondary
    case accent
    case ghost

    var backgroundChroma: UIColor {
        switch self {
        case .primary: return ChromaPalette.crimsonDragon
        case .secondary: return ChromaPalette.buttonSecondary
        case .accent: return ChromaPalette.goldenPhoenix
        case .ghost: return .clear
        }
    }

    var foregroundChroma: UIColor {
        switch self {
        case .primary, .secondary: return ChromaPalette.ivoryPearl
        case .accent: return ChromaPalette.obsidianNight
        case .ghost: return ChromaPalette.goldenPhoenix
        }
    }

    var borderChroma: UIColor {
        switch self {
        case .ghost: return ChromaPalette.goldenPhoenix
        default: return .clear
        }
    }
}

// MARK: - Vessel Button
class VesselButton: UIButton {
    private var morphology: VesselButtonMorphology = .primary
    private let shimmerLayer = CAGradientLayer()
    private var originalTransform: CGAffineTransform = .identity

    init(morphology: VesselButtonMorphology = .primary) {
        self.morphology = morphology
        super.init(frame: .zero)
        configureVessel()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureVessel()
    }

    private func configureVessel() {
        backgroundColor = morphology.backgroundChroma
        setTitleColor(morphology.foregroundChroma, for: .normal)
        setTitleColor(morphology.foregroundChroma.withAlphaComponent(0.6), for: .highlighted)
        titleLabel?.font = TypographyCodex.standardBody()

        layer.cornerRadius = DimensionalSpectrum.cornerRadiusMedium
        layer.borderWidth = morphology == .ghost ? 2 : 0
        layer.borderColor = morphology.borderChroma.cgColor

        applyShadowMantle()
        configureInteractiveStates()
    }

    private func applyShadowMantle() {
        guard morphology != .ghost else { return }
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = DimensionalSpectrum.shadowRadius
        layer.shadowOpacity = DimensionalSpectrum.shadowOpacity
    }

    private func configureInteractiveStates() {
        addTarget(self, action: #selector(vesselDepressed), for: .touchDown)
        addTarget(self, action: #selector(vesselReleased), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }

    @objc private func vesselDepressed() {
        HapticOrchestrator.shared.triggerLightImpact()
        UIView.animate(withDuration: 0.1, delay: 0, options: .curveEaseInOut) {
            self.transform = CGAffineTransform(scaleX: 0.95, y: 0.95)
            self.alpha = 0.9
        }
    }

    @objc private func vesselReleased() {
        UIView.animate(withDuration: 0.2, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.transform = .identity
            self.alpha = 1.0
        }
    }

    func applyIconEmblem(_ systemName: String, position: IconPosition = .leading) {
        let configuration = UIImage.SymbolConfiguration(pointSize: 18, weight: .semibold)
        let icon = UIImage(systemName: systemName, withConfiguration: configuration)
        setImage(icon, for: .normal)
        tintColor = morphology.foregroundChroma

        switch position {
        case .leading:
            semanticContentAttribute = .forceLeftToRight
            imageEdgeInsets = UIEdgeInsets(top: 0, left: -8, bottom: 0, right: 8)
        case .trailing:
            semanticContentAttribute = .forceRightToLeft
            imageEdgeInsets = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: -8)
        }
    }

    enum IconPosition {
        case leading
        case trailing
    }
}

// MARK: - Gradient Vessel Button
class GradientVesselButton: UIButton {
    private let gradientStratum = CAGradientLayer()

    override init(frame: CGRect) {
        super.init(frame: frame)
        configureGradientVessel()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureGradientVessel()
    }

    private func configureGradientVessel() {
        gradientStratum.colors = ChromaPalette.crimsonGradientColors
        gradientStratum.startPoint = CGPoint(x: 0, y: 0)
        gradientStratum.endPoint = CGPoint(x: 1, y: 1)
        gradientStratum.cornerRadius = DimensionalSpectrum.cornerRadiusMedium
        layer.insertSublayer(gradientStratum, at: 0)

        setTitleColor(ChromaPalette.ivoryPearl, for: .normal)
        titleLabel?.font = TypographyCodex.standardBody()

        layer.cornerRadius = DimensionalSpectrum.cornerRadiusMedium
        layer.shadowColor = ChromaPalette.crimsonDragon.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.shadowOpacity = 0.4

        addTarget(self, action: #selector(buttonPressed), for: .touchDown)
        addTarget(self, action: #selector(buttonReleased), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        gradientStratum.frame = bounds
    }

    @objc private func buttonPressed() {
        HapticOrchestrator.shared.triggerMediumImpact()
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform(scaleX: 0.96, y: 0.96)
        }
    }

    @objc private func buttonReleased() {
        UIView.animate(withDuration: 0.2, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0.8, options: .curveEaseOut) {
            self.transform = .identity
        }
    }

    func applyGradientChroma(_ colors: [CGColor]) {
        gradientStratum.colors = colors
    }
}

// MARK: - Circular Vessel Button
class CircularVesselButton: UIButton {
    private let rippleStratum = CAShapeLayer()
    private var vesselDiameter: CGFloat = 60

    init(diameter: CGFloat = 60) {
        self.vesselDiameter = diameter
        super.init(frame: CGRect(x: 0, y: 0, width: diameter, height: diameter))
        configureCircularVessel()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureCircularVessel()
    }

    private func configureCircularVessel() {
        backgroundColor = ChromaPalette.crimsonDragon
        layer.cornerRadius = vesselDiameter / 2
        clipsToBounds = false

        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 8
        layer.shadowOpacity = 0.3

        tintColor = ChromaPalette.ivoryPearl

        addTarget(self, action: #selector(circularPressed), for: .touchDown)
        addTarget(self, action: #selector(circularReleased), for: [.touchUpInside, .touchUpOutside, .touchCancel])
    }

    override var intrinsicContentSize: CGSize {
        return CGSize(width: vesselDiameter, height: vesselDiameter)
    }

    @objc private func circularPressed() {
        HapticOrchestrator.shared.triggerLightImpact()
        UIView.animate(withDuration: 0.1) {
            self.transform = CGAffineTransform(scaleX: 0.9, y: 0.9)
        }
    }

    @objc private func circularReleased() {
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.4, initialSpringVelocity: 1.0, options: .curveEaseOut) {
            self.transform = .identity
        }
    }

    func embedIcon(_ systemName: String) {
        let configuration = UIImage.SymbolConfiguration(pointSize: vesselDiameter * 0.4, weight: .semibold)
        let icon = UIImage(systemName: systemName, withConfiguration: configuration)
        setImage(icon, for: .normal)
    }
}
