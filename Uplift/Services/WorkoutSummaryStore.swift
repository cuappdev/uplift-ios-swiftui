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

}

final class WorkoutSummaryStore: WorkoutSummaryStoring {

    // MARK: - Properties

    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    // MARK: - Functions

    func summaries() -> [WorkoutSummary] {
        guard let data = defaults.data(forKey: Constants.UserDefaultsKeys.workoutSummaries) else { return [] }
        return (try? JSONDecoder().decode([WorkoutSummary].self, from: data)) ?? []
    }

    func save(_ summary: WorkoutSummary) {
        var summaries = summaries()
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
    }

}
