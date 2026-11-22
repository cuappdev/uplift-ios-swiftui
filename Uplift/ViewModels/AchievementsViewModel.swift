//
//  AchievementsViewModel.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/16/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation

extension AchievementsView {

    @MainActor
    class ViewModel: ObservableObject {

        // MARK: - Properties

        @Published private(set) var celebratedBadge: Badge?
        @Published private(set) var stats = BadgeStats(friendCount: 0, gymDays: 0, longestStreakWeeks: 0)
        @Published private var recordedDates: [String: Date] = [:]
        @Published private var seenBadgeIds: Set<String>?

        private let account: String
        private let defaults: UserDefaults
        private let now: () -> Date

        // saved per account so another account on the same phone starts fresh
        private var earnedDatesKey: String {
            "\(Constants.UserDefaultsKeys.badgeEarnedDates).\(account)"
        }

        private var seenBadgesKey: String {
            "\(Constants.UserDefaultsKeys.seenBadges).\(account)"
        }

        init(
            defaults: UserDefaults = .standard,
            account: String? = UserSessionManager.shared.netID,
            now: @escaping () -> Date = Date.init
        ) {
            self.account = account ?? ""
            self.defaults = defaults
            self.now = now
            recordedDates = defaults.dictionary(forKey: earnedDatesKey) as? [String: Date] ?? [:]
            seenBadgeIds = defaults.stringArray(forKey: seenBadgesKey).map(Set.init)
        }

        var earnedBadges: [Badge] {
            stats.earnedBadges
        }

        var displayedBadges: [Badge] {
            Badge.showcase(of: earnedBadges)
        }

        var allBadgesTitle: String {
            "All Badges (\(earnedBadges.count)/\(Badge.all.count))"
        }

        var displayedBadgesTitle: String {
            "Displayed on Profile (\(displayedBadges.count)/\(Constants.Badges.displayedCount))"
        }

        var nextBadge: Badge? {
            Badge.all
                .filter { !isEarned($0) }
                .max { (progress(of: $0), -$0.goal) < (progress(of: $1), -$1.goal) }
        }

        // MARK: - Functions

        func update(user: User?, friendCount: Int?) {
            guard let user else {
                stats = BadgeStats(friendCount: 0, gymDays: 0, longestStreakWeeks: 0)
                return
            }

            stats = BadgeStats(
                friendCount: friendCount ?? 0,
                gymDays: user.totalGymDays,
                longestStreakWeeks: user.maxStreak,
                checkIns: user.workoutHistory.compactMap { Date.fromBackend($0.workoutTime) }
            )
            recordUndatedBadges()
            // wait for the friend count so badges you already had don't get celebrated when friends load
            if seenBadgeIds == nil, friendCount != nil {
                saveSeenBadges(Set(earnedBadges.map(\.id)))
            }
        }

        func celebrateUnseenBadge() -> Badge? {
            guard celebratedBadge == nil, let badge = takeUnseenBadge() else { return nil }
            celebratedBadge = badge
            return badge
        }

        func finishCelebration() {
            celebratedBadge = nil
        }

        func takeUnseenBadge() -> Badge? {
            guard let seenBadgeIds else { return nil }

            let unseen = earnedBadges.filter { !seenBadgeIds.contains($0.id) }
            guard !unseen.isEmpty else { return nil }

            saveSeenBadges(seenBadgeIds.union(unseen.map(\.id)))
            return unseen.max { $0.tier < $1.tier }
        }

        func badges(in category: Badge.Category) -> [Badge] {
            Badge.all.filter { $0.category == category }
        }

        func earnedCount(in category: Badge.Category) -> Int {
            badges(in: category).filter(isEarned).count
        }

        func isEarned(_ badge: Badge) -> Bool {
            badge.isEarned(in: stats)
        }

        func progress(of badge: Badge) -> Double {
            badge.progressFraction(in: stats)
        }

        func title(for category: Badge.Category) -> String {
            "\(category.rawValue) (\(earnedCount(in: category))/\(badges(in: category).count))"
        }

        func nextBadgeTitle(for badge: Badge) -> String {
            "Next up: \(badge.title)"
        }

        func nextBadgeText(for badge: Badge) -> String {
            "\(badge.progress(in: stats))/\(badge.goal) · \(badge.detail)"
        }

        func earnedDate(of badge: Badge) -> Date? {
            guard isEarned(badge) else { return nil }
            return stats.achievedDate(for: badge.metric, goal: badge.goal) ?? recordedDates[badge.id]
        }

        func summary(of badge: Badge) -> String {
            if let date = earnedDate(of: badge) {
                return "Earned \(date.formatted(date: .long, time: .omitted))"
            }
            return "\(badge.progress(in: stats))/\(badge.goal)"
        }

        private func recordUndatedBadges() {
            let undated = earnedBadges.filter { earnedDate(of: $0) == nil }
            guard !undated.isEmpty else { return }

            undated.forEach { recordedDates[$0.id] = now() }
            defaults.set(recordedDates, forKey: earnedDatesKey)
        }

        private func saveSeenBadges(_ ids: Set<String>) {
            seenBadgeIds = ids
            defaults.set(Array(ids), forKey: seenBadgesKey)
        }

    }

}
