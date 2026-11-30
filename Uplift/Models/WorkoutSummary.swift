//
//  WorkoutSummary.swift
//  Uplift
//
//  Created by Kaylee Ulep on 11/11/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation

struct WorkoutSummary: Codable, Hashable, Identifiable {

    // MARK: - Properties

    var description: String
    let endDate: Date
    let gymName: String?
    let id: UUID
    var muscleGroups: [WorkoutMuscleGroup]
    var rating: Int?
    let startDate: Date
    var title: String
    let workoutId: String?

}

extension WorkoutSummary {

    init(activeWorkout: ActiveWorkout, endDate: Date) {
        self.init(
            description: "",
            endDate: endDate,
            gymName: activeWorkout.gymName,
            id: UUID(),
            muscleGroups: [],
            rating: nil,
            startDate: activeWorkout.startDate,
            title: "\(activeWorkout.startDate.formatted(.dateTime.month(.abbreviated).day())) Workout",
            workoutId: activeWorkout.workoutId
        )
    }

}
