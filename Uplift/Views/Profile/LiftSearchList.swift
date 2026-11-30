//
//  LiftSearchList.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/29/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

struct LiftSearchList: View {

    // MARK: - Properties

    @ObservedObject var viewModel: PersonalRecordEditor.ViewModel

    // MARK: - UI

    var body: some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                searchField
                    .padding(.bottom, Constants.PersonalRecords.rowPadding)

                if viewModel.isSearching {
                    results
                } else {
                    browse
                }
            }
            .padding(.horizontal, Constants.Padding.homeHorizontal)
            .padding(.vertical, Constants.PersonalRecords.searchSpacing)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var searchField: some View {
        HStack(spacing: Constants.Friends.rowSpacing) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Constants.Colors.gray04)

            TextField(
                "Search or add a lift",
                text: $viewModel.searchText,
                prompt: Text("Search or add a lift")
                    .foregroundColor(Constants.Colors.gray04)
                    .font(Constants.Fonts.f3)
            )
            .foregroundStyle(Constants.Colors.black)
            .font(Constants.Fonts.f3)
            .textInputAutocapitalization(.words)
            .autocorrectionDisabled()
            .submitLabel(.done)
        }
        .padding(Constants.Friends.searchPadding)
        .background(
            RoundedRectangle(cornerRadius: Constants.Friends.searchCornerRadius)
                .foregroundStyle(Constants.Colors.gray01)
        )
    }

    @ViewBuilder
    private var browse: some View {
        if !viewModel.yourLifts.isEmpty {
            sectionHeader("Your Lifts")

            ForEach(viewModel.yourLifts) { row in
                liftRow(row)
            }

            DividerLine()
                .padding(.vertical, Constants.PersonalRecords.rowPadding)
        }

        sectionHeader("All Lifts")

        ForEach(viewModel.muscleGroups, id: \.self) { muscleGroup in
            muscleSection(muscleGroup)
        }
    }

    private func muscleSection(_ muscleGroup: WorkoutMuscleGroup) -> some View {
        let isExpanded = viewModel.expandedGroup == muscleGroup
        let lifts = viewModel.lifts(in: muscleGroup)

        return VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation {
                    viewModel.toggle(muscleGroup)
                }
            } label: {
                HStack(spacing: Constants.PersonalRecords.chipSpacing) {
                    icon(muscleGroup.image)

                    Text(viewModel.sectionTitle(for: muscleGroup))
                        .font(Constants.Fonts.f2)
                        .foregroundStyle(Constants.Colors.black)

                    Spacer()

                    Text("\(lifts.count)")
                        .font(Constants.Fonts.bodyNormal)
                        .foregroundStyle(Constants.Colors.gray03)

                    DropDownArrow(isExpanded: .constant(isExpanded))
                }
                .frame(height: Constants.PersonalRecords.liftRowHeight)
                .contentShape(Rectangle())
            }
            .accessibilityLabel("\(muscleGroup.title), \(lifts.count) lifts")
            .accessibilityValue(isExpanded ? "Expanded" : "Collapsed")

            if isExpanded {
                ForEach(lifts, id: \.self) { lift in
                    Button {
                        viewModel.choose(lift)
                    } label: {
                        Text(lift)
                            .font(Constants.Fonts.f3)
                            .foregroundStyle(Constants.Colors.black)
                            .frame(
                                maxWidth: .infinity,
                                minHeight: Constants.PersonalRecords.subLiftHeight,
                                alignment: .leading
                            )
                            .padding(.leading, Constants.PersonalRecords.subLiftIndent)
                            .contentShape(Rectangle())
                    }
                }
            }
        }
    }

    @ViewBuilder
    private var results: some View {
        let results = viewModel.searchResults

        if results.isEmpty {
            Text("No lifts match")
                .font(Constants.Fonts.bodyNormal)
                .foregroundStyle(Constants.Colors.gray04)
                .padding(.vertical, Constants.PersonalRecords.rowPadding)
        }

        ForEach(results) { row in
            liftRow(row)
        }

        if let addTitle = viewModel.addTitle {
            if !results.isEmpty {
                DividerLine()
                    .padding(.vertical, Constants.PersonalRecords.rowPadding)
            }

            addRow(addTitle)
        }
    }

    private func addRow(_ title: String) -> some View {
        Button {
            viewModel.addNewLift()
        } label: {
            HStack(spacing: Constants.PersonalRecords.chipSpacing) {
                Image(systemName: "plus")
                    .font(Constants.Fonts.f2)
                    .foregroundStyle(Constants.Colors.gray04)
                    .frame(width: Constants.PersonalRecords.liftIconSize)

                Text(title)
                    .font(Constants.Fonts.f2)
                    .foregroundStyle(Constants.Colors.gray04)
                    .lineLimit(1)

                Spacer()
            }
            .frame(height: Constants.PersonalRecords.liftRowHeight)
            .contentShape(Rectangle())
        }
    }

    // MARK: - Supporting

    private func sectionHeader(_ text: String) -> some View {
        Text(text)
            .font(Constants.Fonts.h2)
            .foregroundStyle(Constants.Colors.black)
            .padding(.top, Constants.PersonalRecords.rowPadding)
    }

    private func liftRow(_ row: PersonalRecordEditor.ViewModel.Row) -> some View {
        Button {
            viewModel.choose(row.name)
        } label: {
            HStack(spacing: Constants.PersonalRecords.chipSpacing) {
                icon(viewModel.icon(for: row))

                Text(row.name)
                    .font(Constants.Fonts.f2)
                    .foregroundStyle(Constants.Colors.black)
                    .lineLimit(1)

                Spacer()

                Text(row.detail)
                    .font(Constants.Fonts.bodyNormal)
                    .foregroundStyle(Constants.Colors.gray03)
            }
            .frame(height: Constants.PersonalRecords.liftRowHeight)
            .contentShape(Rectangle())
        }
    }

    private func icon(_ image: Image) -> some View {
        image
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: Constants.PersonalRecords.liftIconSize, height: Constants.PersonalRecords.liftIconSize)
            .foregroundStyle(Constants.Colors.black)
    }

}
