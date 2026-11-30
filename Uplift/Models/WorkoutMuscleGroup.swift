//
//  WorkoutMuscleGroup.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/28/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

enum WorkoutMuscleGroup: String, CaseIterable, Codable, Hashable {

    case arm = "ARM"
    case leg = "LEG"
    case back = "BACK"
    case chest = "CHEST"
    case shoulder = "SHOULDER"

    var title: String {
        rawValue.capitalized
    }

    var image: Image {
        switch self {
        case .arm:
            return Constants.Images.arm
        case .back:
            return Constants.Images.back
        case .chest:
            return Constants.Images.chest
        case .leg:
            return Constants.Images.leg
        case .shoulder:
            return Constants.Images.shoulder
        }
    }

}
