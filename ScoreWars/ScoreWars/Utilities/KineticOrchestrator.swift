//
//  KineticOrchestrator.swift
//  ScoreWars
//
//  Animation utilities and helpers
//

import UIKit

// MARK: - Kinetic Orchestrator (Animation Manager)
class KineticOrchestrator {
    static let shared = KineticOrchestrator()

    private init() {}

    // MARK: - Standard Animations

    func executeSpringEntrance(
        view: UIView,
        delay: TimeInterval = 0,
        duration: TimeInterval = 0.6,
        damping: CGFloat = 0.7,
        velocity: CGFloat = 0.5,
        completion: (() -> Void)? = nil
    ) {
        view.alpha = 0
        view.transform = CGAffineTransform(translationX: 0, y: 50).scaledBy(x: 0.8, y: 0.8)

        UIView.animate(
            withDuration: duration,
            delay: delay,
            usingSpringWithDamping: damping,
            initialSpringVelocity: velocity,
            options: .curveEaseOut
        ) {
            view.alpha = 1
            view.transform = .identity
        } completion: { _ in
            completion?()
        }
    }

    func executeScaleEntrance(
        view: UIView,
        delay: TimeInterval = 0,
        duration: TimeInterval = 0.4,
        completion: (() -> Void)? = nil
    ) {
        view.alpha = 0
        view.transform = CGAffineTransform(scaleX: 0.3, y: 0.3)

        UIView.animate(
            withDuration: duration,
            delay: delay,
            usingSpringWithDamping: 0.6,
            initialSpringVelocity: 0.8,
            options: .curveEaseOut
        ) {
            view.alpha = 1
            view.transform = .identity
        } completion: { _ in
            completion?()
        }
    }

    func executeFadeEntrance(
        view: UIView,
        delay: TimeInterval = 0,
        duration: TimeInterval = 0.3,
        completion: (() -> Void)? = nil
    ) {
        view.alpha = 0

        UIView.animate(withDuration: duration, delay: delay) {
            view.alpha = 1
        } completion: { _ in
            completion?()
        }
    }

    func executeSlideEntrance(
        view: UIView,
        direction: SlideDirection,
        delay: TimeInterval = 0,
        duration: TimeInterval = 0.5,
        completion: (() -> Void)? = nil
    ) {
        let offset: CGAffineTransform
        switch direction {
        case .fromLeft: offset = CGAffineTransform(translationX: -100, y: 0)
        case .fromRight: offset = CGAffineTransform(translationX: 100, y: 0)
        case .fromTop: offset = CGAffineTransform(translationX: 0, y: -100)
        case .fromBottom: offset = CGAffineTransform(translationX: 0, y: 100)
        }

        view.alpha = 0
        view.transform = offset

        UIView.animate(
            withDuration: duration,
            delay: delay,
            usingSpringWithDamping: 0.8,
            initialSpringVelocity: 0.5,
            options: .curveEaseOut
        ) {
            view.alpha = 1
            view.transform = .identity
        } completion: { _ in
            completion?()
        }
    }

    // MARK: - Exit Animations

    func executeFadeExit(
        view: UIView,
        duration: TimeInterval = 0.3,
        completion: (() -> Void)? = nil
    ) {
        UIView.animate(withDuration: duration) {
            view.alpha = 0
        } completion: { _ in
            completion?()
        }
    }

    func executeScaleExit(
        view: UIView,
        duration: TimeInterval = 0.3,
        completion: (() -> Void)? = nil
    ) {
        UIView.animate(withDuration: duration) {
            view.alpha = 0
            view.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        } completion: { _ in
            completion?()
        }
    }

    // MARK: - Interactive Animations

    func executePulse(view: UIView, scale: CGFloat = 1.1, duration: TimeInterval = 0.15) {
        UIView.animate(withDuration: duration, animations: {
            view.transform = CGAffineTransform(scaleX: scale, y: scale)
        }) { _ in
            UIView.animate(withDuration: duration) {
                view.transform = .identity
            }
        }
    }

    func executeShake(view: UIView, intensity: CGFloat = 10, duration: TimeInterval = 0.5) {
        let animation = CAKeyframeAnimation(keyPath: "transform.translation.x")
        animation.timingFunction = CAMediaTimingFunction(name: .easeOut)
        animation.duration = duration
        animation.values = [0, -intensity, intensity, -intensity/2, intensity/2, 0]
        view.layer.add(animation, forKey: "shake")
    }

    func executeBounce(view: UIView, height: CGFloat = 20, duration: TimeInterval = 0.4) {
        UIView.animate(
            withDuration: duration / 2,
            delay: 0,
            usingSpringWithDamping: 0.5,
            initialSpringVelocity: 0.8,
            options: .curveEaseOut
        ) {
            view.transform = CGAffineTransform(translationX: 0, y: -height)
        } completion: { _ in
            UIView.animate(
                withDuration: duration / 2,
                delay: 0,
                usingSpringWithDamping: 0.5,
                initialSpringVelocity: 0.5,
                options: .curveEaseIn
            ) {
                view.transform = .identity
            }
        }
    }

    // MARK: - Continuous Animations

    func executeFloatingAnimation(view: UIView, amplitude: CGFloat = 10, duration: TimeInterval = 2.0) {
        UIView.animate(
            withDuration: duration,
            delay: 0,
            options: [.repeat, .autoreverse, .curveEaseInOut]
        ) {
            view.transform = CGAffineTransform(translationX: 0, y: -amplitude)
        }
    }

    func executePulsingGlow(layer: CALayer, color: CGColor, duration: TimeInterval = 1.5) {
        let animation = CABasicAnimation(keyPath: "shadowOpacity")
        animation.fromValue = 0.3
        animation.toValue = 0.8
        animation.duration = duration
        animation.autoreverses = true
        animation.repeatCount = .infinity
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)

        layer.shadowColor = color
        layer.shadowRadius = 15
        layer.add(animation, forKey: "pulsingGlow")
    }

    func executeRotationAnimation(view: UIView, duration: TimeInterval = 2.0) {
        let rotation = CABasicAnimation(keyPath: "transform.rotation")
        rotation.fromValue = 0
        rotation.toValue = CGFloat.pi * 2
        rotation.duration = duration
        rotation.repeatCount = .infinity
        view.layer.add(rotation, forKey: "rotation")
    }

    // MARK: - Staggered Animations

    func executeStaggeredEntrance(
        views: [UIView],
        staggerDelay: TimeInterval = 0.1,
        animationType: StaggerAnimationType = .spring,
        completion: (() -> Void)? = nil
    ) {
        let group = DispatchGroup()

        for (index, view) in views.enumerated() {
            group.enter()
            let delay = TimeInterval(index) * staggerDelay

            switch animationType {
            case .spring:
                executeSpringEntrance(view: view, delay: delay) {
                    group.leave()
                }
            case .scale:
                executeScaleEntrance(view: view, delay: delay) {
                    group.leave()
                }
            case .fade:
                executeFadeEntrance(view: view, delay: delay) {
                    group.leave()
                }
            }
        }

        group.notify(queue: .main) {
            completion?()
        }
    }

    // MARK: - Transition Animations

    func executeFlipTransition(
        container: UIView,
        fromView: UIView,
        toView: UIView,
        duration: TimeInterval = 0.5,
        completion: (() -> Void)? = nil
    ) {
        toView.isHidden = true

        UIView.transition(
            with: container,
            duration: duration,
            options: .transitionFlipFromRight
        ) {
            fromView.isHidden = true
            toView.isHidden = false
        } completion: { _ in
            completion?()
        }
    }

    // MARK: - Enums

    enum SlideDirection {
        case fromLeft
        case fromRight
        case fromTop
        case fromBottom
    }

    enum StaggerAnimationType {
        case spring
        case scale
        case fade
    }
}

// MARK: - UIView Animation Extensions
extension UIView {
    func applyKineticSpringEntrance(delay: TimeInterval = 0) {
        KineticOrchestrator.shared.executeSpringEntrance(view: self, delay: delay)
    }

    func applyKineticScaleEntrance(delay: TimeInterval = 0) {
        KineticOrchestrator.shared.executeScaleEntrance(view: self, delay: delay)
    }

    func applyKineticPulse() {
        KineticOrchestrator.shared.executePulse(view: self)
    }

    func applyKineticShake() {
        KineticOrchestrator.shared.executeShake(view: self)
    }

    func applyKineticBounce() {
        KineticOrchestrator.shared.executeBounce(view: self)
    }

    func applyKineticFloating() {
        KineticOrchestrator.shared.executeFloatingAnimation(view: self)
    }
}

// MARK: - CALayer Animation Extensions
extension CALayer {
    func applyPulsingGlow(color: UIColor) {
        KineticOrchestrator.shared.executePulsingGlow(layer: self, color: color.cgColor)
    }

    func removePulsingGlow() {
        removeAnimation(forKey: "pulsingGlow")
    }
}
