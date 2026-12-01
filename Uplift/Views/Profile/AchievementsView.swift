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
    @ObservedObject var recordsViewModel: PersonalRecordsView.ViewModel
    let onShowAllBadges: () -> Void
    let onSelectBadge: (Badge) -> Void
    let onShowRecords: () -> Void

    @State private var editorRequest: PersonalRecordEditor.Request?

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

            Button(action: onShowRecords) {
                sectionHeader("My PRs")
            }
            .padding(.top, Constants.Achievements.sectionSpacing)

            if recordsViewModel.records.isEmpty {
                emptyRecordsCard
            } else {
                PersonalRecordStack(viewModel: recordsViewModel) { record in
                    editorRequest = PersonalRecordEditor.Request(lift: record.lift)
                }
            }
        }
        .fullScreenCover(item: $editorRequest) { request in
            PersonalRecordEditor(viewModel: recordsViewModel, lift: request.lift)
        }
    }

    private var emptyRecordsCard: some View {
        Button {
            editorRequest = PersonalRecordEditor.Request(lift: "")
        } label: {
            HStack(spacing: Constants.Achievements.cardSpacing) {
                Constants.Images.prSeal
                    .resizable()
                    .scaledToFit()
                    .frame(width: Constants.Achievements.nextBadgeSize, height: Constants.Achievements.nextBadgeSize)
                    .overlay {
                        Constants.Images.dumbbellOutline
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(
                                width: Constants.Achievements.sealIconSize,
                                height: Constants.Achievements.sealIconSize
                            )
                            .foregroundStyle(Constants.Colors.white)
                    }

                VStack(alignment: .leading, spacing: Constants.Achievements.textSpacing) {
                    Text("Log your first lift")
                        .font(Constants.Fonts.h3)
                        .foregroundStyle(Constants.Colors.black)

                    Text(recordsViewModel.levelUpText)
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
