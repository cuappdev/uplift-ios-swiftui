//
//  WorkoutSummaryStore.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/29/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation
import OSLog

protocol WorkoutSummaryStoring {
    func summaries() -> [WorkoutSummary]
    func save(_ summary: WorkoutSummary)
    func clear()
}

extension WorkoutSummaryStoring {

    func summary(for workoutId: String) -> WorkoutSummary? {
        summaries().first { $0.workoutId == workoutId }
    }

    func summary(matching summary: WorkoutSummary) -> WorkoutSummary? {
        summaries().first { $0.id == summary.id || ($0.workoutId != nil && $0.workoutId == summary.workoutId) }
    }

}

final class WorkoutSummaryStore: WorkoutSummaryStoring {

    // MARK: - Properties

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - Functions

    func summaries() -> [WorkoutSummary] {
        storedSummaries()
    }

    func save(_ summary: WorkoutSummary) {
        var summaries = storedSummaries()
        summaries.removeAll { $0.id == summary.id || ($0.workoutId != nil && $0.workoutId == summary.workoutId) }
        summaries.append(summary)

        do {
            let data = try JSONEncoder().encode(summaries)
            defaults.set(data, forKey: Constants.UserDefaultsKeys.workoutSummaries)
        } catch {
            Logger.services.error("Error in WorkoutSummaryStore.save: \(error.localizedDescription)")
        }
    }

    func clear() {
        defaults.removeObject(forKey: Constants.UserDefaultsKeys.workoutSummaries)
        defaults.removeObject(forKey: Constants.UserDefaultsKeys.unreadableWorkoutSummaries)
    }

    // MARK: - Helpers

    private func storedSummaries() -> [WorkoutSummary] {
        guard let data = defaults.data(forKey: Constants.UserDefaultsKeys.workoutSummaries) else { return [] }

        do {
            return try JSONDecoder().decode([WorkoutSummary].self, from: data)
        } catch {
            Logger.services.error("Error in WorkoutSummaryStore.storedSummaries: \(error.localizedDescription)")
            // set the unreadable data aside instead of overwriting it, so new saves still go through
            defaults.set(data, forKey: Constants.UserDefaultsKeys.unreadableWorkoutSummaries)
            defaults.removeObject(forKey: Constants.UserDefaultsKeys.workoutSummaries)
            return []
        }
    }

}
