//
//  Lift.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/29/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation

struct Lift: Hashable {

    // MARK: - Properties

    let isPerHand: Bool
    let muscleGroup: WorkoutMuscleGroup
    let name: String
    let nicknames: [String]

    // MARK: - Init

    init(_ name: String, _ muscleGroup: WorkoutMuscleGroup, isPerHand: Bool = false, nicknames: [String] = []) {
        self.isPerHand = isPerHand
        self.muscleGroup = muscleGroup
        self.name = name
        self.nicknames = nicknames
    }

    // MARK: - Functions

    // "Bench  Press", "bench-press" and "BENCH PRESS" are all the same lift
    static func key(for name: String) -> String {
        name.lowercased().filter { $0.isLetter || $0.isNumber }
    }

    static func named(_ name: String) -> Lift? {
        let key = key(for: name)
        return catalog.first { Lift.key(for: $0.name) == key }
    }

    // MARK: - Catalog

    static let catalog = [
        Lift("Bench Press", .chest),
        Lift("Incline Bench Press", .chest),
        Lift("Decline Bench Press", .chest),
        Lift("Dumbbell Bench Press", .chest, isPerHand: true),
        Lift("Incline Dumbbell Press", .chest, isPerHand: true),
        Lift("Dumbbell Fly", .chest, isPerHand: true),
        Lift("Cable Fly", .chest),
        Lift("Chest Press Machine", .chest),
        Lift("Pec Deck", .chest),
        Lift("Weighted Dip", .chest),

        Lift("Deadlift", .back),
        Lift("Sumo Deadlift", .back),
        Lift("Rack Pull", .back),
        Lift("Barbell Row", .back),
        Lift("Dumbbell Row", .back, isPerHand: true),
        Lift("T-Bar Row", .back),
        Lift("Seated Cable Row", .back),
        Lift("Lat Pulldown", .back),
        Lift("Weighted Pull Up", .back),
        Lift("Weighted Chin Up", .back),
        Lift("Back Extension", .back),
        Lift("Shrug", .back),

        Lift("Squat", .leg),
        Lift("Front Squat", .leg),
        Lift("Hack Squat", .leg),
        Lift("Goblet Squat", .leg),
        Lift("Leg Press", .leg),
        Lift("Romanian Deadlift", .leg, nicknames: ["rdl"]),
        Lift("Hip Thrust", .leg),
        Lift("Bulgarian Split Squat", .leg, isPerHand: true, nicknames: ["bss"]),
        Lift("Walking Lunge", .leg, isPerHand: true),
        Lift("Leg Extension", .leg),
        Lift("Leg Curl", .leg),
        Lift("Calf Raise", .leg),

        Lift("Overhead Press", .shoulder, nicknames: ["ohp", "military press"]),
        Lift("Dumbbell Shoulder Press", .shoulder, isPerHand: true),
        Lift("Arnold Press", .shoulder, isPerHand: true),
        Lift("Machine Shoulder Press", .shoulder),
        Lift("Lateral Raise", .shoulder, isPerHand: true),
        Lift("Front Raise", .shoulder, isPerHand: true),
        Lift("Rear Delt Fly", .shoulder, isPerHand: true),
        Lift("Upright Row", .shoulder),
        Lift("Face Pull", .shoulder),

        Lift("Bicep Curl", .arm, isPerHand: true),
        Lift("Barbell Curl", .arm),
        Lift("Hammer Curl", .arm, isPerHand: true),
        Lift("Preacher Curl", .arm),
        Lift("Cable Curl", .arm),
        Lift("Tricep Pushdown", .arm),
        Lift("Skull Crusher", .arm),
        Lift("Overhead Tricep Extension", .arm),
        Lift("Close-Grip Bench Press", .arm, nicknames: ["cgbp"])
    ]

}
