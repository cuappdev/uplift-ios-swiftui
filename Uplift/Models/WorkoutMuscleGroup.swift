//
//  WorkoutMuscleGroup.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/28/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation

/// A muscle group a user can tag a workout with, matching the backend's `MuscleGroupEnum`.
enum WorkoutMuscleGroup: String, CaseIterable, Codable, Hashable {

    case arm = "ARM"
    case back = "BACK"
    case chest = "CHEST"
    case leg = "LEG"
    case shoulder = "SHOULDER"

    var title: String {
        switch self {
        case .arm:
            return "Arms"
        case .back:
            return "Back"
        case .chest:
            return "Chest"
        case .leg:
            return "Legs"
        case .shoulder:
            return "Shoulders"
        }
    }

}
