//
//  BadgesView.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/18/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

struct BadgesView: View {

    // MARK: - Properties

    @ObservedObject var viewModel: AchievementsView.ViewModel
    @State private var selectedBadge: Badge?

    // MARK: - UI

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: Constants.Achievements.pageSpacing) {
                Text(viewModel.allBadgesTitle)
                    .font(Constants.Fonts.h2)
                    .foregroundStyle(Constants.Colors.black)

                if !viewModel.displayedBadges.isEmpty {
                    section(title: viewModel.displayedBadgesTitle, badges: viewModel.displayedBadges)
                }

                ForEach(Badge.Category.allCases, id: \.self) { category in
                    section(title: viewModel.title(for: category), badges: viewModel.badges(in: category))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Constants.Padding.homeHorizontal)
            .padding(.vertical, Constants.Friends.contentVerticalPadding)
        }
        .pushedScreen(title: "My Badges")
        .badgeDetail($selectedBadge, viewModel: viewModel)
    }

    private func section(title: String, badges: [Badge]) -> some View {
        VStack(alignment: .leading, spacing: Constants.Achievements.sectionSpacing) {
            Text(title)
                .font(Constants.Fonts.bodySemibold)
                .foregroundStyle(Constants.Colors.black)

            BadgeGrid(badges: badges, stats: viewModel.stats) { badge in
                withAnimation {
                    selectedBadge = badge
                }
            }
        }
    }

}
