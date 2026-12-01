//
//  BadgeTests.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/15/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation
import Testing
@testable import Uplift

struct BadgeTests {

    private func badge(_ id: String) -> Badge? {
        Badge.all.first { $0.id == id }
    }

    @Test func hasUniqueIds() {
        #expect(Set(Badge.all.map(\.id)).count == Badge.all.count)
    }

    @Test func earnsAtGoal() throws {
        let tenWorkouts = try #require(badge("workouts-10"))

        #expect(!tenWorkouts.isEarned(in: BadgeStats(friendCount: 0, gymDays: 9, longestStreakWeeks: 0)))
        #expect(tenWorkouts.isEarned(in: BadgeStats(friendCount: 0, gymDays: 10, longestStreakWeeks: 0)))
    }

    @Test func usesStatForCategory() throws {
        let stats = BadgeStats(friendCount: 5, gymDays: 0, longestStreakWeeks: 3)

        #expect(try #require(badge("friends-5")).isEarned(in: stats))
        #expect(try #require(badge("streaks-3")).isEarned(in: stats))
        #expect(try #require(badge("workouts-3")).isEarned(in: stats) == false)
    }

    @Test func capsProgressAtGoal() throws {
        let threeWorkouts = try #require(badge("workouts-3"))
        let stats = BadgeStats(friendCount: 0, gymDays: 50, longestStreakWeeks: 0)

        #expect(threeWorkouts.progress(in: stats) == 3)
    }

    @Test func datesWorkoutBadgesByGymDay() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = try #require(TimeZone(identifier: "America/New_York"))

        func checkIn(_ day: Int, _ hour: Int) throws -> Date {
            try #require(calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour)))
        }

        let stats = BadgeStats(
            friendCount: 0,
            gymDays: 3,
            longestStreakWeeks: 0,
            checkIns: [try checkIn(7, 6), try checkIn(7, 20), try checkIn(8, 22), try checkIn(28, 12)],
            calendar: calendar
        )

        #expect(stats.achievedDate(for: .gymDays, goal: 3) == calendar.startOfDay(for: try checkIn(28, 12)))
        #expect(stats.achievedDate(for: .gymDays, goal: 4) == nil)
        #expect(stats.achievedDate(for: .friends, goal: 1) == nil)
    }

    @Test func matchesTheBadgesInTheDesigns() {
        #expect(Badge.all.count == 23)
        #expect(Badge.Category.allCases == [.workouts, .friends, .streaks])
    }

    @Test func titlesTheFirstWorkoutBadgeInGymDays() throws {
        #expect(try #require(badge("workouts-3")).title == "3 Gym Days")
        #expect(try #require(badge("workouts-7")).title == "7 Workouts")
    }

    @Test func picksArtLevelsLikeTheDesigns() throws {
        #expect(try #require(badge("workouts-15")).art == .gem(level: 1))
        #expect(try #require(badge("workouts-20")).art == .gem(level: 2))
        #expect(try #require(badge("workouts-40")).art == .gem(level: 4))
        #expect(try #require(badge("friends-10")).art == .wreath(level: 1))
        #expect(try #require(badge("friends-30")).art == .wreath(level: 2))
        #expect(try #require(badge("friends-50")).art == .wreath(level: 3))
    }

    @Test func labelsLongStreaksInMonths() throws {
        #expect(try #require(badge("streaks-1")).title == "1 Week")
        #expect(try #require(badge("streaks-7")).title == "7 Weeks")
        #expect(try #require(badge("streaks-8")).title == "2 Months")
        #expect(try #require(badge("streaks-8")).number == 2)
    }

}
