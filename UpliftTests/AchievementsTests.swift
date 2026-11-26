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

    private let defaults = UserDefaults(suiteName: UUID().uuidString) ?? .standard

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

    private func makeViewModel(now: Date) -> AchievementsView.ViewModel {
        AchievementsView.ViewModel(defaults: defaults, now: { now })
    }

    @Test func displaysHardestEarnedBadges() {
        let viewModel = makeViewModel(now: .distantFuture)
        viewModel.update(user: makeUser(gymDays: 100, streakWeeks: 26), friendCount: 50)

        let displayed = viewModel.displayedBadges.map(\.id)
        #expect(displayed.count == Constants.Badges.displayedCount)
        #expect(displayed.contains("workouts-40"))
        #expect(displayed.contains("streaks-16"))
        #expect(!displayed.contains("workouts-3"))
        #expect(displayed.contains("friends-50"))
    }

    @Test func picksClosestBadgeAsNext() {
        let viewModel = makeViewModel(now: .distantFuture)
        viewModel.update(user: makeUser(gymDays: 9, streakWeeks: 0), friendCount: 0)

        #expect(viewModel.nextBadge?.id == "workouts-10")
        #expect(viewModel.nextBadge.map(viewModel.nextBadgeTitle) == "Next up: 10 Workouts")
        #expect(viewModel.nextBadge.map(viewModel.nextBadgeText) == "9/10 · Check in at the gym on 10 different days.")
    }

    @Test func recordsDateForBadgesWithoutHistory() throws {
        let earnedOn = Date(timeIntervalSince1970: 1_800_000_000)
        let viewModel = makeViewModel(now: earnedOn)
        viewModel.update(user: makeUser(gymDays: 0, streakWeeks: 1), friendCount: 0)

        let later = AchievementsView.ViewModel(defaults: defaults, now: { .distantFuture })
        later.update(user: makeUser(gymDays: 0, streakWeeks: 1), friendCount: 0)

        let oneWeek = try #require(Badge.all.first { $0.id == "streaks-1" })
        #expect(later.earnedDate(of: oneWeek) == earnedOn)
    }

    @Test func summarizesLockedBadges() throws {
        let viewModel = makeViewModel(now: .distantFuture)
        viewModel.update(user: makeUser(gymDays: 7, streakWeeks: 0), friendCount: 0)

        let tenWorkouts = try #require(Badge.all.first { $0.id == "workouts-10" })

        #expect(viewModel.summary(of: tenWorkouts) == "7/10")
    }

    @Test func celebratesOnlyNewBadges() throws {
        let viewModel = makeViewModel(now: .distantPast)
        viewModel.update(user: makeUser(gymDays: 3, streakWeeks: 0), friendCount: 0)

        #expect(viewModel.takeUnseenBadge() == nil)

        viewModel.update(user: makeUser(gymDays: 20, streakWeeks: 0), friendCount: 0)
        #expect(viewModel.takeUnseenBadge()?.id == "workouts-20")
        #expect(viewModel.takeUnseenBadge() == nil)
    }

    @Test func waitsForFriendsBeforeCelebrating() {
        let viewModel = makeViewModel(now: .distantFuture)
        viewModel.update(user: makeUser(gymDays: 3, streakWeeks: 0), friendCount: nil)
        viewModel.update(user: makeUser(gymDays: 3, streakWeeks: 0), friendCount: 10)

        #expect(viewModel.celebrateUnseenBadge() == nil)
    }

    @Test func celebratesOnceUntilFinished() {
        let viewModel = makeViewModel(now: .distantFuture)
        viewModel.update(user: makeUser(gymDays: 3, streakWeeks: 0), friendCount: 0)
        viewModel.update(user: makeUser(gymDays: 7, streakWeeks: 0), friendCount: 0)

        #expect(viewModel.celebrateUnseenBadge()?.id == "workouts-7")
        #expect(viewModel.celebratedBadge?.id == "workouts-7")

        viewModel.finishCelebration()
        #expect(viewModel.celebratedBadge == nil)
    }

    @Test func doesNotCelebrateAnotherAccountsOldBadges() {
        let first = AchievementsView.ViewModel(defaults: defaults, account: "abc123", now: { .distantFuture })
        first.update(user: makeUser(gymDays: 3, streakWeeks: 0), friendCount: 0)

        let second = AchievementsView.ViewModel(defaults: defaults, account: "xyz789", now: { .distantFuture })
        second.update(user: makeUser(gymDays: 20, streakWeeks: 0), friendCount: 0)

        #expect(second.takeUnseenBadge() == nil)
    }

    @Test func clearsStatsWithoutUser() {
        let viewModel = makeViewModel(now: .distantFuture)
        viewModel.update(user: makeUser(gymDays: 10, streakWeeks: 0), friendCount: 0)
        viewModel.update(user: nil, friendCount: 0)

        #expect(viewModel.earnedBadges.isEmpty)
    }

    @Test func tiltsBadgeFromDragAndClamps() {
        let motion = MotionManager()
        let distance = Constants.Holographic.dragDistance
        let small = CGSize(width: distance / 2, height: -distance / 4)
        let large = CGSize(width: distance * 3, height: -distance * 3)

        #expect(motion.tilt(adding: small) == CGSize(width: 0.5, height: -0.25))
        #expect(motion.tilt(adding: large) == CGSize(width: 1, height: -1))
    }

}
