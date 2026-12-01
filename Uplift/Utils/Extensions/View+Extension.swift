//
//  View+Extension.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/25/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import ConfettiSwiftUI
import SwiftUI

extension View {

    func celebrationConfetti(trigger: Binding<Int>) -> some View {
        confettiCannon(
            trigger: trigger,
            num: Constants.Confetti.count,
            colors: Constants.Confetti.colors,
            confettiSize: Constants.Confetti.size,
            openingAngle: Constants.Confetti.openingAngle,
            closingAngle: Constants.Confetti.closingAngle,
            radius: Constants.Confetti.radius,
            hapticFeedback: false
        )
    }

}
