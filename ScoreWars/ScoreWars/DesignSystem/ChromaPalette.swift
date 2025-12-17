//
//  ChromaPalette.swift
//  ScoreWars
//
//  Design system colors and theme
//

import UIKit

// MARK: - Chroma Palette (Color System)
struct ChromaPalette {
    // Primary colors - Mahjong inspired
    static let jadeEmperor = UIColor(hex: "#1A4D2E")      // Deep jade green
    static let crimsonDragon = UIColor(hex: "#C41E3A")   // Chinese red
    static let goldenPhoenix = UIColor(hex: "#FFD700")   // Imperial gold
    static let ivoryPearl = UIColor(hex: "#FFFFF0")      // Ivory white
    static let obsidianNight = UIColor(hex: "#1C1C1E")   // Deep black

    // Background gradients
    static let celestialAzure = UIColor(hex: "#0F2027")
    static let midnightSapphire = UIColor(hex: "#203A43")
    static let twilightTeal = UIColor(hex: "#2C5364")

    // Accent colors for zones
    static let alphaZoneCrimson = UIColor(hex: "#E74C3C")
    static let betaZoneSapphire = UIColor(hex: "#3498DB")
    static let gammaZoneEmerald = UIColor(hex: "#27AE60")

    // Tile suit colors
    static let hagsyVermillion = UIColor(hex: "#E74C3C")
    static let bisndCerulean = UIColor(hex: "#3498DB")
    static let foystViridian = UIColor(hex: "#27AE60")
    static let gayruAmethyst = UIColor(hex: "#9B59B6")

    // UI element colors
    static let parchmentBeige = UIColor(hex: "#F5E6D3")
    static let shadowUmbra = UIColor(hex: "#2C2C2E")
    static let glowAurum = UIColor(hex: "#F39C12")
    static let mistSilver = UIColor(hex: "#BDC3C7")

    // Button states
    static let buttonPrimary = UIColor(hex: "#C41E3A")
    static let buttonSecondary = UIColor(hex: "#2C5364")
    static let buttonDisabled = UIColor(hex: "#7F8C8D")

    // Gradient configurations
    static var imperialGradientColors: [CGColor] {
        return [celestialAzure.cgColor, midnightSapphire.cgColor, twilightTeal.cgColor]
    }

    static var goldenGradientColors: [CGColor] {
        return [UIColor(hex: "#FFD700").cgColor, UIColor(hex: "#FFA500").cgColor]
    }

    static var crimsonGradientColors: [CGColor] {
        return [UIColor(hex: "#C41E3A").cgColor, UIColor(hex: "#8B0000").cgColor]
    }
}

// MARK: - UIColor Hex Extension
extension UIColor {
    convenience init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)

        let red = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgb & 0x0000FF) / 255.0

        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }

    func withLuminanceShift(_ delta: CGFloat) -> UIColor {
        var hue: CGFloat = 0
        var saturation: CGFloat = 0
        var brightness: CGFloat = 0
        var alpha: CGFloat = 0

        getHue(&hue, saturation: &saturation, brightness: &brightness, alpha: &alpha)
        return UIColor(hue: hue, saturation: saturation, brightness: min(max(brightness + delta, 0), 1), alpha: alpha)
    }
}

// MARK: - Typography Codex
struct TypographyCodex {
    static func monumentalTitle() -> UIFont {
        return UIFont.systemFont(ofSize: 42, weight: .black)
    }

    static func heroicHeadline() -> UIFont {
        return UIFont.systemFont(ofSize: 32, weight: .bold)
    }

    static func prominentLabel() -> UIFont {
        return UIFont.systemFont(ofSize: 24, weight: .semibold)
    }

    static func standardBody() -> UIFont {
        return UIFont.systemFont(ofSize: 18, weight: .medium)
    }

    static func auxiliaryCaption() -> UIFont {
        return UIFont.systemFont(ofSize: 14, weight: .regular)
    }

    static func numericalDisplay() -> UIFont {
        return UIFont.monospacedDigitSystemFont(ofSize: 36, weight: .bold)
    }

    static func compactNumeral() -> UIFont {
        return UIFont.monospacedDigitSystemFont(ofSize: 20, weight: .semibold)
    }
}

// MARK: - Dimensional Constants
struct DimensionalSpectrum {
    static let cornerRadiusSmall: CGFloat = 8
    static let cornerRadiusMedium: CGFloat = 16
    static let cornerRadiusLarge: CGFloat = 24
    static let cornerRadiusXLarge: CGFloat = 32

    static let paddingMinimal: CGFloat = 4
    static let paddingCompact: CGFloat = 8
    static let paddingStandard: CGFloat = 16
    static let paddingGenerous: CGFloat = 24
    static let paddingExpansive: CGFloat = 32

    static let tileWidthCompact: CGFloat = 50
    static let tileWidthStandard: CGFloat = 65
    static let tileWidthExpanded: CGFloat = 80

    static let buttonHeightCompact: CGFloat = 44
    static let buttonHeightStandard: CGFloat = 56
    static let buttonHeightProminent: CGFloat = 64

    static let shadowRadius: CGFloat = 10
    static let shadowOpacity: Float = 0.3
}

// MARK: - Haptic Orchestrator
class HapticOrchestrator {
    static let shared = HapticOrchestrator()

    private let impactLight = UIImpactFeedbackGenerator(style: .light)
    private let impactMedium = UIImpactFeedbackGenerator(style: .medium)
    private let impactHeavy = UIImpactFeedbackGenerator(style: .heavy)
    private let notificationGenerator = UINotificationFeedbackGenerator()
    private let selectionGenerator = UISelectionFeedbackGenerator()

    private init() {
        prepareFeedbackGenerators()
    }

    func prepareFeedbackGenerators() {
        impactLight.prepare()
        impactMedium.prepare()
        impactHeavy.prepare()
        notificationGenerator.prepare()
        selectionGenerator.prepare()
    }

    func triggerLightImpact() {
        impactLight.impactOccurred()
    }

    func triggerMediumImpact() {
        impactMedium.impactOccurred()
    }

    func triggerHeavyImpact() {
        impactHeavy.impactOccurred()
    }

    func triggerSuccessNotification() {
        notificationGenerator.notificationOccurred(.success)
    }

    func triggerWarningNotification() {
        notificationGenerator.notificationOccurred(.warning)
    }

    func triggerErrorNotification() {
        notificationGenerator.notificationOccurred(.error)
    }

    func triggerSelectionChange() {
        selectionGenerator.selectionChanged()
    }
}
