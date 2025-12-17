//
//  TerritorialZoneView.swift
//  ScoreWars
//
//  Zone container view for game areas
//

import UIKit

// MARK: - Territorial Zone View
class TerritorialZoneView: UIView {
    private let demarcation: TerritorialDemarcation
    private let headerStrip = UIView()
    private let zoneIdentifier = UILabel()
    private let aggregateDisplay = UILabel()
    private let contentArea = UIView()
    private let tilesStackView = UIStackView()
    private let pulseStratum = CAShapeLayer()

    private var displayedShards: [CeramicShardView] = []

    init(demarcation: TerritorialDemarcation) {
        self.demarcation = demarcation
        super.init(frame: .zero)
        constructZoneArchitecture()
    }

    required init?(coder: NSCoder) {
        self.demarcation = .alphaEnclave
        super.init(coder: coder)
        constructZoneArchitecture()
    }

    private func constructZoneArchitecture() {
        backgroundColor = ChromaPalette.shadowUmbra.withAlphaComponent(0.8)
        layer.cornerRadius = DimensionalSpectrum.cornerRadiusSmall
        layer.borderWidth = 1.5
        layer.borderColor = UIColor(hex: demarcation.chromaticIdentifier).cgColor
        clipsToBounds = true

        // Header strip
        headerStrip.backgroundColor = UIColor(hex: demarcation.chromaticIdentifier)
        addSubview(headerStrip)
        headerStrip.translatesAutoresizingMaskIntoConstraints = false

        // Zone identifier
        zoneIdentifier.text = "Zone \(demarcation.rawValue)"
        zoneIdentifier.font = UIFont.systemFont(ofSize: 12, weight: .medium)
        zoneIdentifier.textColor = ChromaPalette.ivoryPearl
        headerStrip.addSubview(zoneIdentifier)
        zoneIdentifier.translatesAutoresizingMaskIntoConstraints = false

        // Aggregate display - make score more prominent
        aggregateDisplay.text = "0"
        aggregateDisplay.font = UIFont.monospacedDigitSystemFont(ofSize: 18, weight: .heavy)
        aggregateDisplay.textColor = ChromaPalette.ivoryPearl
        aggregateDisplay.textAlignment = .right
        aggregateDisplay.layer.shadowColor = UIColor.black.cgColor
        aggregateDisplay.layer.shadowOffset = CGSize(width: 1, height: 1)
        aggregateDisplay.layer.shadowRadius = 2
        aggregateDisplay.layer.shadowOpacity = 0.8
        headerStrip.addSubview(aggregateDisplay)
        aggregateDisplay.translatesAutoresizingMaskIntoConstraints = false

        // Content area
        contentArea.backgroundColor = .clear
        addSubview(contentArea)
        contentArea.translatesAutoresizingMaskIntoConstraints = false

        // Tiles stack
        tilesStackView.axis = .horizontal
        tilesStackView.distribution = .fillEqually
        tilesStackView.spacing = 4
        tilesStackView.alignment = .center
        contentArea.addSubview(tilesStackView)
        tilesStackView.translatesAutoresizingMaskIntoConstraints = false

        applyConstraintMatrix()

        if demarcation.isPlayerControlled {
            addPlayerIndicator()
        }
    }

    private func applyConstraintMatrix() {
        NSLayoutConstraint.activate([
            headerStrip.topAnchor.constraint(equalTo: topAnchor),
            headerStrip.leadingAnchor.constraint(equalTo: leadingAnchor),
            headerStrip.trailingAnchor.constraint(equalTo: trailingAnchor),
            headerStrip.heightAnchor.constraint(equalToConstant: 28),

            zoneIdentifier.leadingAnchor.constraint(equalTo: headerStrip.leadingAnchor, constant: 10),
            zoneIdentifier.centerYAnchor.constraint(equalTo: headerStrip.centerYAnchor),

            aggregateDisplay.trailingAnchor.constraint(equalTo: headerStrip.trailingAnchor, constant: -10),
            aggregateDisplay.centerYAnchor.constraint(equalTo: headerStrip.centerYAnchor),

            contentArea.topAnchor.constraint(equalTo: headerStrip.bottomAnchor),
            contentArea.leadingAnchor.constraint(equalTo: leadingAnchor),
            contentArea.trailingAnchor.constraint(equalTo: trailingAnchor),
            contentArea.bottomAnchor.constraint(equalTo: bottomAnchor),

            tilesStackView.centerXAnchor.constraint(equalTo: contentArea.centerXAnchor),
            tilesStackView.centerYAnchor.constraint(equalTo: contentArea.centerYAnchor),
            tilesStackView.topAnchor.constraint(greaterThanOrEqualTo: contentArea.topAnchor, constant: 2),
            tilesStackView.bottomAnchor.constraint(lessThanOrEqualTo: contentArea.bottomAnchor, constant: -2),
            tilesStackView.leadingAnchor.constraint(greaterThanOrEqualTo: contentArea.leadingAnchor, constant: 4),
            tilesStackView.trailingAnchor.constraint(lessThanOrEqualTo: contentArea.trailingAnchor, constant: -4)
        ])
    }

    private func addPlayerIndicator() {
        let indicatorLabel = UILabel()
        indicatorLabel.text = "YOU"
        indicatorLabel.font = UIFont.systemFont(ofSize: 10, weight: .bold)
        indicatorLabel.textColor = ChromaPalette.goldenPhoenix
        indicatorLabel.backgroundColor = ChromaPalette.obsidianNight.withAlphaComponent(0.8)
        indicatorLabel.layer.cornerRadius = 6
        indicatorLabel.clipsToBounds = true
        indicatorLabel.textAlignment = .center
        headerStrip.addSubview(indicatorLabel)
        indicatorLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            indicatorLabel.centerXAnchor.constraint(equalTo: headerStrip.centerXAnchor),
            indicatorLabel.centerYAnchor.constraint(equalTo: headerStrip.centerYAnchor),
            indicatorLabel.widthAnchor.constraint(equalToConstant: 32),
            indicatorLabel.heightAnchor.constraint(equalToConstant: 16)
        ])
    }

    func updateAggregate(_ value: Int, operator arithmeticVessel: ArithmeticVessel) {
        let previousValue = Int(aggregateDisplay.text ?? "0") ?? 0

        UIView.transition(with: aggregateDisplay, duration: 0.3, options: .transitionFlipFromTop) {
            self.aggregateDisplay.text = "\(value)"
        }

        if value != previousValue {
            animateValueChange(increased: value > previousValue)
        }
    }

    private func animateValueChange(increased: Bool) {
        let color = increased ? ChromaPalette.gammaZoneEmerald : ChromaPalette.alphaZoneCrimson
        aggregateDisplay.textColor = color

        UIView.animate(withDuration: 0.15, animations: {
            self.aggregateDisplay.transform = CGAffineTransform(scaleX: 1.2, y: 1.2)
        }) { _ in
            UIView.animate(withDuration: 0.15) {
                self.aggregateDisplay.transform = .identity
                self.aggregateDisplay.textColor = ChromaPalette.goldenPhoenix
            }
        }
    }

    func insertShardView(_ shardView: CeramicShardView, animated: Bool = true) {
        displayedShards.append(shardView)

        shardView.translatesAutoresizingMaskIntoConstraints = false
        tilesStackView.addArrangedSubview(shardView)

        // Use appropriately sized tiles in zones
        let tileWidth: CGFloat = 48
        NSLayoutConstraint.activate([
            shardView.widthAnchor.constraint(equalToConstant: tileWidth),
            shardView.heightAnchor.constraint(equalToConstant: tileWidth * 1.3)
        ])

        if animated {
            shardView.alpha = 0
            shardView.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)

            UIView.animate(withDuration: 0.4, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5, options: .curveEaseOut) {
                shardView.alpha = 1
                shardView.transform = .identity
            }
        }
    }

    func clearAllShards() {
        displayedShards.forEach { $0.removeFromSuperview() }
        displayedShards.removeAll()
        aggregateDisplay.text = "0"
    }

    func highlightAsVictor() {
        UIView.animate(withDuration: 0.3) {
            self.layer.borderWidth = 4
            self.layer.borderColor = ChromaPalette.goldenPhoenix.cgColor
        }

        addVictoryGlow()
    }

    private func addVictoryGlow() {
        layer.shadowColor = ChromaPalette.goldenPhoenix.cgColor
        layer.shadowRadius = 15
        layer.shadowOpacity = 0.8
        layer.shadowOffset = .zero
        clipsToBounds = false
    }

    func displayFinalPoints(_ points: Int) {
        // Background pill for better visibility
        let pillContainer = UIView()
        pillContainer.backgroundColor = ChromaPalette.obsidianNight.withAlphaComponent(0.85)
        pillContainer.layer.cornerRadius = 20
        pillContainer.layer.borderWidth = 2
        pillContainer.layer.borderColor = ChromaPalette.goldenPhoenix.cgColor
        pillContainer.alpha = 0
        addSubview(pillContainer)
        pillContainer.translatesAutoresizingMaskIntoConstraints = false

        let pointsLabel = UILabel()
        pointsLabel.text = "+\(points)"
        pointsLabel.font = UIFont.monospacedDigitSystemFont(ofSize: 28, weight: .heavy)
        pointsLabel.textColor = ChromaPalette.goldenPhoenix
        pointsLabel.textAlignment = .center
        pointsLabel.layer.shadowColor = UIColor.black.cgColor
        pointsLabel.layer.shadowOffset = CGSize(width: 1, height: 1)
        pointsLabel.layer.shadowRadius = 3
        pointsLabel.layer.shadowOpacity = 1.0
        pillContainer.addSubview(pointsLabel)
        pointsLabel.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            pillContainer.centerXAnchor.constraint(equalTo: contentArea.centerXAnchor),
            pillContainer.centerYAnchor.constraint(equalTo: contentArea.centerYAnchor),
            pillContainer.widthAnchor.constraint(equalToConstant: 70),
            pillContainer.heightAnchor.constraint(equalToConstant: 40),

            pointsLabel.centerXAnchor.constraint(equalTo: pillContainer.centerXAnchor),
            pointsLabel.centerYAnchor.constraint(equalTo: pillContainer.centerYAnchor)
        ])

        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.6, initialSpringVelocity: 0.5, options: .curveEaseOut) {
            pillContainer.alpha = 1
            pillContainer.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        } completion: { _ in
            UIView.animate(withDuration: 0.3, delay: 1.0) {
                pillContainer.alpha = 0
            } completion: { _ in
                pillContainer.removeFromSuperview()
            }
        }
    }
}
