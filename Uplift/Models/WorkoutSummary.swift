//
//  WorkoutSummary.swift
//  Uplift
//
//  Created by Kaylee Ulep on 11/11/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation

/// The details a user saves after finishing a workout.
struct WorkoutSummary: Codable, Hashable, Identifiable {

    // MARK: - Properties

    /// The workout's notes.
    var description: String

    /// When the workout ended.
    let endDate: Date

    /// The name of the gym the workout was at.
    let gymName: String?

    /// The local ID of the summary.
    let id: UUID

    /// The muscle groups the workout worked.
    var muscleGroups: [WorkoutMuscleGroup]

    /// How satisfied the user was with the workout, from 0 to 5.
    var rating: Int

    /// When the workout started.
    let startDate: Date

    /// The workout's name.
    var title: String

    /// The ID of the workout logged at check-in, used to match the summary to workout history.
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
            rating: 0,
            startDate: activeWorkout.startDate,
            title: "",
            workoutId: activeWorkout.workoutId
        )
    }

}
