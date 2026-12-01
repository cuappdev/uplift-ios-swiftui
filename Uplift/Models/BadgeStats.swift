//
//  BadgeStats.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/14/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation

struct BadgeStats: Hashable {

    // MARK: - Types

    enum Metric: Hashable {
        case friends
        case gymDays
        case longestStreakWeeks
    }

    // MARK: - Properties

    let friendCount: Int
    let gymDays: Int
    let longestStreakWeeks: Int

    private let gymDayDates: [Date]

    // MARK: - Init

    init(
        friendCount: Int,
        gymDays: Int,
        longestStreakWeeks: Int,
        checkIns: [Date] = [],
        calendar: Calendar = .current
    ) {
        self.friendCount = friendCount
        self.gymDays = gymDays
        self.longestStreakWeeks = longestStreakWeeks
        gymDayDates = Array(Set(checkIns.map { calendar.startOfDay(for: $0) })).sorted()
    }

    var earnedBadges: [Badge] {
        Badge.all.filter { $0.isEarned(in: self) }
    }

    // MARK: - Functions

    func achievedDate(for metric: Metric, goal: Int) -> Date? {
        guard metric == .gymDays, goal > 0, goal <= gymDayDates.count else { return nil }
        return gymDayDates[goal - 1]
    }

    func value(for metric: Metric) -> Int {
        switch metric {
        case .friends:
            friendCount
        case .gymDays:
            gymDays
        case .longestStreakWeeks:
            longestStreakWeeks
        }
    }

}
