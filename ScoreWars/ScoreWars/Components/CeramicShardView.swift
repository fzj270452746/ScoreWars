//
//  CeramicShardView.swift
//  ScoreWars
//
//  Mahjong tile view component
//

import UIKit

// MARK: - Ceramic Shard View Delegate
protocol CeramicShardViewEmissary: AnyObject {
    func shardWasSelected(_ shardView: CeramicShardView)
}

// MARK: - Shard Presentation Mode
enum ShardPresentationMode {
    case concealed   // Shows back of tile
    case revealed    // Shows front of tile
    case disabled    // Grayed out, non-interactive
}

// MARK: - Ceramic Shard View
class CeramicShardView: UIView {
    weak var emissary: CeramicShardViewEmissary?

    private(set) var ceramicShard: CeramicShard?
    private var presentationMode: ShardPresentationMode = .concealed

    private let containerVessel = UIView()
    private let tileImageView = UIImageView()
    private let backPatternView = UIView()

    private var isCurrentlySelected = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        constructShardArchitecture()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        constructShardArchitecture()
    }

    private func constructShardArchitecture() {
        // Container vessel - transparent background, no border
        containerVessel.backgroundColor = .clear
        containerVessel.layer.cornerRadius = DimensionalSpectrum.cornerRadiusSmall
        containerVessel.clipsToBounds = true
        addSubview(containerVessel)
        containerVessel.translatesAutoresizingMaskIntoConstraints = false

        // Tile image view
        tileImageView.contentMode = .scaleAspectFit
        tileImageView.clipsToBounds = true
        containerVessel.addSubview(tileImageView)
        tileImageView.translatesAutoresizingMaskIntoConstraints = false

        // Back pattern view
        backPatternView.backgroundColor = ChromaPalette.jadeEmperor
        backPatternView.layer.cornerRadius = DimensionalSpectrum.cornerRadiusSmall
        backPatternView.layer.borderWidth = 1
        backPatternView.layer.borderColor = ChromaPalette.goldenPhoenix.withAlphaComponent(0.5).cgColor
        containerVessel.addSubview(backPatternView)
        backPatternView.translatesAutoresizingMaskIntoConstraints = false

        constructBackPattern()

        // Tap gesture
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(shardTapped))
        addGestureRecognizer(tapGesture)
        isUserInteractionEnabled = true

        applyConstraintMatrix()
    }

    private func constructBackPattern() {
        // Create decorative pattern for tile back
        let patternLayer = CAShapeLayer()
        let patternPath = UIBezierPath()

        // Diamond pattern
        let size: CGFloat = 20
        for row in 0..<5 {
            for col in 0..<4 {
                let xOffset = CGFloat(col) * size + (row % 2 == 0 ? 0 : size / 2)
                let yOffset = CGFloat(row) * size * 0.6

                let diamondPath = UIBezierPath()
                diamondPath.move(to: CGPoint(x: xOffset + size/2, y: yOffset))
                diamondPath.addLine(to: CGPoint(x: xOffset + size, y: yOffset + size/2))
                diamondPath.addLine(to: CGPoint(x: xOffset + size/2, y: yOffset + size))
                diamondPath.addLine(to: CGPoint(x: xOffset, y: yOffset + size/2))
                diamondPath.close()
                patternPath.append(diamondPath)
            }
        }

        patternLayer.path = patternPath.cgPath
        patternLayer.fillColor = ChromaPalette.goldenPhoenix.withAlphaComponent(0.3).cgColor
        patternLayer.strokeColor = ChromaPalette.goldenPhoenix.withAlphaComponent(0.5).cgColor
        patternLayer.lineWidth = 0.5
        backPatternView.layer.addSublayer(patternLayer)
    }

    private func applyConstraintMatrix() {
        NSLayoutConstraint.activate([
            containerVessel.topAnchor.constraint(equalTo: topAnchor),
            containerVessel.leadingAnchor.constraint(equalTo: leadingAnchor),
            containerVessel.trailingAnchor.constraint(equalTo: trailingAnchor),
            containerVessel.bottomAnchor.constraint(equalTo: bottomAnchor),

            tileImageView.topAnchor.constraint(equalTo: containerVessel.topAnchor),
            tileImageView.leadingAnchor.constraint(equalTo: containerVessel.leadingAnchor),
            tileImageView.trailingAnchor.constraint(equalTo: containerVessel.trailingAnchor),
            tileImageView.bottomAnchor.constraint(equalTo: containerVessel.bottomAnchor),

            backPatternView.topAnchor.constraint(equalTo: containerVessel.topAnchor),
            backPatternView.leadingAnchor.constraint(equalTo: containerVessel.leadingAnchor),
            backPatternView.trailingAnchor.constraint(equalTo: containerVessel.trailingAnchor),
            backPatternView.bottomAnchor.constraint(equalTo: containerVessel.bottomAnchor)
        ])
    }

    func configureShard(_ shard: CeramicShard, mode: ShardPresentationMode = .concealed) {
        self.ceramicShard = shard
        self.presentationMode = mode

        let image = UIImage(named: shard.assetMoniker)
        tileImageView.image = image

        updatePresentationMode()
    }

    private func updatePresentationMode() {
        switch presentationMode {
        case .concealed:
            tileImageView.isHidden = true
            backPatternView.isHidden = false
            isUserInteractionEnabled = true
            alpha = 1.0

        case .revealed:
            tileImageView.isHidden = false
            backPatternView.isHidden = true
            isUserInteractionEnabled = false
            alpha = 1.0

        case .disabled:
            tileImageView.isHidden = false
            backPatternView.isHidden = true
            isUserInteractionEnabled = false
            alpha = 0.5
        }
    }

    func transitionToRevealed(animated: Bool = true, completion: (() -> Void)? = nil) {
        guard animated else {
            presentationMode = .revealed
            updatePresentationMode()
            completion?()
            return
        }

        // Flip animation
        UIView.transition(with: containerVessel, duration: 0.4, options: .transitionFlipFromRight) {
            self.presentationMode = .revealed
            self.updatePresentationMode()
        } completion: { _ in
            completion?()
        }
    }

    func applySelectionHighlight() {
        isCurrentlySelected = true

        UIView.animate(withDuration: 0.2) {
            self.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        }
    }

    func removeSelectionHighlight() {
        isCurrentlySelected = false

        UIView.animate(withDuration: 0.2) {
            self.transform = .identity
        }
    }

    @objc private func shardTapped() {
        guard presentationMode == .concealed else { return }
        HapticOrchestrator.shared.triggerMediumImpact()
        emissary?.shardWasSelected(self)
    }

    func animateEntrance(delay: TimeInterval) {
        alpha = 0
        transform = CGAffineTransform(translationX: 0, y: 50).scaledBy(x: 0.5, y: 0.5)

        UIView.animate(withDuration: 0.5, delay: delay, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            self.alpha = 1
            self.transform = .identity
        }
    }

    func animateToZone(targetFrame: CGRect, delay: TimeInterval, completion: @escaping () -> Void) {
        UIView.animate(withDuration: 0.6, delay: delay, usingSpringWithDamping: 0.7, initialSpringVelocity: 0.3, options: .curveEaseInOut) {
            self.frame = targetFrame
        } completion: { _ in
            completion()
        }
    }
}
