//
//  AchievementsTests.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/16/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation
import Testing
@testable import Uplift

@MainActor
struct AchievementsTests {

    private func makeUser(gymDays: Int, streakWeeks: Int) -> User {
        User(
            id: "1",
            email: nil,
            name: "Test",
            netId: "abc123",
            workoutGoal: 3,
            activeStreak: 0,
            maxStreak: streakWeeks,
            lastStreak: 0,
            lastGoalChange: "",
            encodedImage: nil,
            goalHistory: nil,
            totalGymDays: gymDays,
            streakStart: nil,
            workoutHistory: []
        )
    }

    @Test func displaysHardestEarnedBadges() {
        let viewModel = AchievementsView.ViewModel()
        viewModel.update(user: makeUser(gymDays: 100, streakWeeks: 26), friendCount: 50)

        let displayed = viewModel.displayedBadges.map(\.id)
        #expect(displayed.count == Constants.Badges.displayedCount)
        #expect(displayed.contains("workouts-40"))
        #expect(displayed.contains("streaks-16"))
        #expect(!displayed.contains("workouts-3"))
        #expect(displayed.contains("friends-50"))
    }

    @Test func picksClosestBadgeAsNext() {
        let viewModel = AchievementsView.ViewModel()
        viewModel.update(user: makeUser(gymDays: 9, streakWeeks: 0), friendCount: 0)

        #expect(viewModel.nextBadge?.id == "workouts-10")
        #expect(viewModel.nextBadge.map(viewModel.nextBadgeTitle) == "Next up: 10 Workouts")
        #expect(viewModel.nextBadge.map(viewModel.nextBadgeText) == "9/10 · Check in at the gym on 10 different days.")
    }

    @Test func clearsStatsWithoutUser() {
        let viewModel = AchievementsView.ViewModel()
        viewModel.update(user: makeUser(gymDays: 10, streakWeeks: 0), friendCount: 0)
        viewModel.update(user: nil, friendCount: 0)

        #expect(viewModel.earnedBadges.isEmpty)
    }

}
