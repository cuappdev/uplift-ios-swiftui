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

        @Published private(set) var stats = BadgeStats(friendCount: 0, gymDays: 0, longestStreakWeeks: 0)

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

        func update(user: User?, friendCount: Int) {
            guard let user else {
                stats = BadgeStats(friendCount: 0, gymDays: 0, longestStreakWeeks: 0)
                return
            }

            stats = BadgeStats(
                friendCount: friendCount,
                gymDays: user.totalGymDays,
                longestStreakWeeks: user.maxStreak
            )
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

    }

}
