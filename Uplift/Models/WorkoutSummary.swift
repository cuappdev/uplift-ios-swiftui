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
    let endDate: Date?
    let gymName: String?
    let id: UUID
    let isAutoLogged: Bool
    var muscleGroups: [WorkoutMuscleGroup]
    var rating: Int?
    let startDate: Date
    var title: String
    let workoutId: String?

    var hasDetails: Bool {
        !muscleGroups.isEmpty || !description.isEmpty || rating != nil
    }

}

extension WorkoutSummary {

    init(activeWorkout: ActiveWorkout, endDate: Date, isAutoLogged: Bool = false) {
        self.init(
            description: "",
            endDate: endDate,
            gymName: activeWorkout.gymName,
            id: UUID(),
            isAutoLogged: isAutoLogged,
            muscleGroups: [],
            rating: nil,
            startDate: activeWorkout.startDate,
            title: Self.title(for: activeWorkout.startDate),
            workoutId: activeWorkout.workoutId
        )
    }

    init?(workout: Workout) {
        guard let startDate = WorkoutTimeFormatter.isoToDate(workout.workoutTime) else { return nil }
        self.init(
            description: "",
            endDate: nil,
            gymName: workout.gymName,
            id: UUID(),
            isAutoLogged: true,
            muscleGroups: [],
            rating: nil,
            startDate: startDate,
            title: Self.title(for: startDate),
            workoutId: workout.id
        )
    }

    private static func title(for date: Date) -> String {
        let day = date.formatted(.dateTime.month(.abbreviated).day().locale(Locale(identifier: "en_US_POSIX")))
        return "\(day) Workout"
    }

}
