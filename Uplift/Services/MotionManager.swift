//
//  MotionManager.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/21/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import CoreMotion
import Foundation

@MainActor
class MotionManager: ObservableObject {

    // MARK: - Properties

    @Published private(set) var tilt: CGSize = .zero

    private let manager = CMMotionManager()
    private var reference: CMAttitude?

    // MARK: - Functions

    func start() {
        guard manager.isDeviceMotionAvailable, !manager.isDeviceMotionActive else { return }

        reference = nil
        manager.deviceMotionUpdateInterval = Constants.Holographic.updateInterval
        manager.startDeviceMotionUpdates(to: .main) { [weak self] motion, _ in
            guard let self, let attitude = motion?.attitude else { return }

            if let reference {
                attitude.multiply(byInverseOf: reference)
            } else {
                reference = attitude.copy() as? CMAttitude
            }

            tilt = Self.clamped(
                CGSize(
                    width: attitude.roll / Constants.Holographic.maxAngle,
                    height: attitude.pitch / Constants.Holographic.maxAngle
                )
            )
        }
    }

    func stop() {
        manager.stopDeviceMotionUpdates()
        tilt = .zero
    }

    func tilt(adding drag: CGSize) -> CGSize {
        Self.clamped(
            CGSize(
                width: tilt.width + drag.width / Constants.Holographic.dragDistance,
                height: tilt.height + drag.height / Constants.Holographic.dragDistance
            )
        )
    }

    private static func clamped(_ tilt: CGSize) -> CGSize {
        CGSize(width: max(-1, min(1, tilt.width)), height: max(-1, min(1, tilt.height)))
    }

}
