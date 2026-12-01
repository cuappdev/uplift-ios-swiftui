//
//  AchievementsView.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/17/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

struct AchievementsView: View {

    // MARK: - Properties

    @ObservedObject var viewModel: ViewModel
    let onShowAllBadges: () -> Void
    let onSelectBadge: (Badge) -> Void

    // MARK: - UI

    var body: some View {
        VStack(alignment: .leading, spacing: Constants.Achievements.sectionSpacing) {
            Button(action: onShowAllBadges) {
                sectionHeader("My Badges")
            }

            if viewModel.displayedBadges.isEmpty {
                Text("Check in at the gym to earn your first badge.")
                    .font(Constants.Fonts.bodyNormal)
                    .foregroundStyle(Constants.Colors.gray04)
            } else {
                BadgeGrid(badges: viewModel.displayedBadges, stats: viewModel.stats, onSelect: onSelectBadge)
            }

            nextBadgeCard
        }
    }

    @ViewBuilder
    private var nextBadgeCard: some View {
        if let badge = viewModel.nextBadge {
            HStack(spacing: Constants.Achievements.cardSpacing) {
                BadgeView(
                    badge: badge,
                    isEarned: false,
                    progress: viewModel.progress(of: badge),
                    size: Constants.Achievements.nextBadgeSize,
                    showsTitle: false
                )

                VStack(alignment: .leading, spacing: Constants.Achievements.textSpacing) {
                    Text(viewModel.nextBadgeTitle(for: badge))
                        .font(Constants.Fonts.h3)
                        .foregroundStyle(Constants.Colors.black)

                    Text(viewModel.nextBadgeText(for: badge))
                        .font(Constants.Fonts.labelNormal)
                        .foregroundStyle(Constants.Colors.gray04)
                }

                Spacer(minLength: 0)
            }
            .padding(Constants.Achievements.cardPadding)
            .background(Constants.Colors.lightGray)
            .clipShape(RoundedRectangle(cornerRadius: Constants.Achievements.cardCornerRadius))
        }
    }

    private func sectionHeader(_ title: String) -> some View {
        HStack {
            Text(title)
                .font(Constants.Fonts.h2)
                .foregroundStyle(Constants.Colors.gray04)

            Spacer()

            Image(systemName: "chevron.right")
                .resizable()
                .frame(
                    width: Constants.Achievements.chevronSize.width,
                    height: Constants.Achievements.chevronSize.height
                )
                .foregroundStyle(Constants.Colors.gray03)
        }
    }

}
