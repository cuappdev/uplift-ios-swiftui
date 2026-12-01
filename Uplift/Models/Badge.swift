//
//  Badge.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/14/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation

struct Badge: Hashable, Identifiable {

    // MARK: - Types

    enum Art: Hashable {
        case flame(level: Int)
        case gem(level: Int)
        case wreath(level: Int)
    }

    enum Category: String, CaseIterable {
        case workouts = "Workouts"
        case friends = "Friends"
        case streaks = "Streaks"
    }

    // MARK: - Properties

    let art: Art
    let category: Category
    let detail: String
    let goal: Int
    let id: String
    let isLegendary: Bool
    let metric: BadgeStats.Metric
    let number: Int?
    let title: String

    // MARK: - Init

    init(
        art: Art,
        category: Category,
        detail: String,
        goal: Int,
        id: String,
        isLegendary: Bool = false,
        metric: BadgeStats.Metric,
        number: Int? = nil,
        title: String
    ) {
        self.art = art
        self.category = category
        self.detail = detail
        self.goal = goal
        self.id = id
        self.isLegendary = isLegendary
        self.metric = metric
        self.number = number
        self.title = title
    }

    // MARK: - Functions

    var tier: Int {
        Badge.all.filter { $0.category == category }.firstIndex(of: self) ?? 0
    }

    func progress(in stats: BadgeStats) -> Int {
        min(stats.value(for: metric), goal)
    }

    func progressFraction(in stats: BadgeStats) -> Double {
        Double(progress(in: stats)) / Double(goal)
    }

    func isEarned(in stats: BadgeStats) -> Bool {
        stats.value(for: metric) >= goal
    }

}

// MARK: - Catalog

extension Badge {

    static let all = workouts + friends + streaks

    static func showcase(of earned: [Badge]) -> [Badge] {
        let bestPerCategory = Category.allCases.compactMap { category in
            earned.filter { $0.category == category }.max { $0.tier < $1.tier }
        }
        let rest = earned
            .filter { !bestPerCategory.contains($0) }
            .sorted { $0.tier > $1.tier }
        let picked = (bestPerCategory + rest).prefix(Constants.Badges.displayedCount)
        return earned.filter(picked.contains)
    }

    private static let workouts = [3, 7, 10, 15, 20, 30, 40].map { goal in
        Badge(
            art: .gem(level: gemLevel(for: goal)),
            category: .workouts,
            detail: "Check in at the gym on \(goal) different days.",
            goal: goal,
            id: "workouts-\(goal)",
            isLegendary: goal == 40,
            metric: .gymDays,
            number: goal,
            title: goal == 3 ? "3 Gym Days" : "\(goal) Workouts"
        )
    }

    private static let streaks = [1, 2, 3, 4, 5, 6, 7, 8, 12, 16].map { weeks in
        let isMonths = weeks >= 8
        let number = isMonths ? weeks / 4 : weeks
        let unit = isMonths ? "Month" : "Week"
        return Badge(
            art: .flame(level: isMonths ? 2 : 1),
            category: .streaks,
            detail: "Hit your weekly goal \(weeks) week\(weeks == 1 ? "" : "s") in a row.",
            goal: weeks,
            id: "streaks-\(weeks)",
            isLegendary: weeks >= 16,
            metric: .longestStreakWeeks,
            number: number,
            title: "\(number) \(unit)\(number == 1 ? "" : "s")"
        )
    }

    private static let friends = [5, 10, 20, 30, 40, 50].map { goal in
        Badge(
            art: .wreath(level: wreathLevel(for: goal)),
            category: .friends,
            detail: "Add \(goal) friends on Uplift.",
            goal: goal,
            id: "friends-\(goal)",
            isLegendary: goal >= 50,
            metric: .friends,
            number: goal,
            title: "\(goal) Friends"
        )
    }

    private static func gemLevel(for goal: Int) -> Int {
        switch goal {
        case ..<20: 1
        case ..<30: 2
        case ..<40: 3
        default: 4
        }
    }

    private static func wreathLevel(for goal: Int) -> Int {
        switch goal {
        case ..<20: 1
        case ..<40: 2
        default: 3
        }
    }

}
