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

    private let account: () -> String?
    private let defaults: UserDefaults

    // summaries are kept per account so another account on the same phone never sees them
    private var key: String {
        "\(Constants.UserDefaultsKeys.workoutSummaries).\(account() ?? "")"
    }

    private var unreadableKey: String {
        "\(Constants.UserDefaultsKeys.unreadableWorkoutSummaries).\(account() ?? "")"
    }

    init(defaults: UserDefaults = .standard, account: @escaping () -> String? = { UserSessionManager.shared.netID }) {
        self.account = account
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
            defaults.set(data, forKey: key)
        } catch {
            Logger.services.error("Error in WorkoutSummaryStore.save: \(error.localizedDescription)")
        }
    }

    // MARK: - Helpers

    private func storedSummaries() -> [WorkoutSummary] {
        guard let data = defaults.data(forKey: key) else { return [] }

        do {
            return try JSONDecoder().decode([WorkoutSummary].self, from: data)
        } catch {
            Logger.services.error("Error in WorkoutSummaryStore.storedSummaries: \(error.localizedDescription)")
            // set the unreadable data aside instead of overwriting it, so new saves still go through
            defaults.set(data, forKey: unreadableKey)
            defaults.removeObject(forKey: key)
            return []
        }
    }

}
