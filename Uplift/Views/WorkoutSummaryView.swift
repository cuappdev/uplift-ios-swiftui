//
//  WorkoutSummaryView.swift
//  Uplift
//
//  Created by Kaylee Ulep on 10/28/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

struct WorkoutSummaryView: View {

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @State private var editorRequest: PersonalRecordEditor.Request?
    @State private var isSlidingAway = false
    @StateObject private var viewModel: ViewModel

    let presentation: Presentation
    private let recordsViewModel: PersonalRecordsView.ViewModel?

    // MARK: - Init

    init(summary: WorkoutSummary) {
        _viewModel = StateObject(wrappedValue: ViewModel(summary: summary))
        self.presentation = .pushed
        self.recordsViewModel = nil
    }

    init(
        viewModel: ViewModel,
        recordsViewModel: PersonalRecordsView.ViewModel,
        namespace: Namespace.ID,
        onMinimize: @escaping () -> Void,
        onClose: @escaping () -> Void
    ) {
        _viewModel = StateObject(wrappedValue: viewModel)
        self.presentation = .workoutCard(namespace: namespace, onMinimize: onMinimize, onClose: onClose)
        self.recordsViewModel = recordsViewModel
    }

    private var namespace: Namespace.ID? {
        guard case .workoutCard(let namespace, _, _) = presentation else { return nil }
        return namespace
    }

    private var isPushed: Bool {
        namespace == nil
    }

    // MARK: - UI

    var body: some View {
        VStack(spacing: 0) {
            header

            ScrollView {
                content
                    .padding(.horizontal, Constants.WorkoutSummary.horizontalPadding)
                    .padding(.vertical, Constants.WorkoutSummary.sectionSpacing)
            }
            .scrollDismissesKeyboard(.interactively)
            .fadeInOnAppear()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background {
            Constants.WorkoutInProgress.cardShape
                .fill(Constants.Colors.white)
                .ignoresSafeArea()
                .matchedGeometry(id: Constants.WorkoutInProgress.cardId, in: namespace)
        }
        .slidesAway(isSlidingAway)
        // the card and history can each save while the other is open
        .onAppear(perform: viewModel.reloadSavedSummary)
        .fullScreenCover(item: $editorRequest) { request in
            if let recordsViewModel {
                PersonalRecordEditor(
                    viewModel: recordsViewModel,
                    lift: request.lift,
                    expandedGroup: viewModel.muscleGroupToLog
                )
            }
        }
        // the card sits in the root stack, so only a pushed summary should touch the nav bar
        .navigationBarBackButtonHidden(isPushed)
        .toolbar(isPushed ? .hidden : .automatic, for: .navigationBar)
        .accessibilityAddTraits(isPushed ? [] : .isModal)
    }

    private var header: some View {
        ZStack {
            Text(viewModel.headerTitle)
                .font(Constants.Fonts.h2)
                .foregroundStyle(Constants.Colors.black)
                .lineLimit(1)
                .matchedGeometry(id: Constants.WorkoutInProgress.titleId, in: namespace)
                .padding(.horizontal, Constants.WorkoutSummary.headerTitlePadding)

            HStack {
                Button(action: backTapped) {
                    backIcon
                }

                Spacer()

                if viewModel.showsEditIcon {
                    Button {
                        viewModel.edit()
                    } label: {
                        headerIcon(Constants.Images.pencil, size: Constants.WorkoutSummary.headerIconSize)
                    }
                }
            }
        }
        .padding(.horizontal, Constants.WorkoutSummary.headerHorizontalPadding)
        .padding(.vertical, Constants.WorkoutSummary.headerVerticalPadding)
        .background {
            (viewModel.isEditing ? Constants.Colors.white : Constants.Colors.lightGray)
                .ignoresSafeArea(edges: .top)
        }
        .overlay(alignment: .bottom) {
            if viewModel.isEditing {
                DividerLine()
            }
        }
    }

    @ViewBuilder
    private var backIcon: some View {
        if viewModel.isEditing {
            headerIcon(Constants.Images.chevronDown, size: Constants.WorkoutInProgress.chevronSize)
                .frame(height: Constants.WorkoutInProgress.chevronLayoutHeight)
        } else {
            headerIcon(Constants.Images.arrowLeft, size: Constants.WorkoutSummary.headerIconSize)
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: Constants.WorkoutSummary.sectionSpacing) {
            if viewModel.isEditing {
                Text(viewModel.summary.title)
                    .font(Constants.Fonts.f2Regular)
                    .foregroundStyle(Constants.Colors.black)
            }

            if viewModel.showsAutoLoggedBanner {
                autoLoggedBanner
            }

            infoSection

            if viewModel.showsNoDetails {
                noDetails
            } else {
                details
            }

            if viewModel.canLogLift, recordsViewModel != nil {
                capsuleButton("Log a Lift", icon: Image(systemName: "plus")) {
                    editorRequest = PersonalRecordEditor.Request(lift: "")
                }
            }
        }
    }

    private var autoLoggedBanner: some View {
        HStack(spacing: Constants.WorkoutSummary.bannerSpacing) {
            Constants.Images.check
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(
                    width: Constants.WorkoutSummary.bannerIconSize,
                    height: Constants.WorkoutSummary.bannerIconSize
                )

            Text("Logged workout automatically. Click edit to add information.")
                .font(Constants.Fonts.labelNormal)
        }
        .foregroundStyle(Constants.Colors.black)
        .padding(Constants.WorkoutSummary.bannerPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Constants.Colors.lightYellow)
        .clipShape(RoundedRectangle(cornerRadius: Constants.WorkoutSummary.bannerCornerRadius))
    }

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: Constants.WorkoutSummary.infoSpacing) {
            infoRow(label: "Location", value: viewModel.locationText)

            if let durationText = viewModel.durationText {
                infoRow(label: "Duration", value: durationText)
            }

            infoRow(label: "Date", value: viewModel.dateText)
        }
    }

    private var noDetails: some View {
        VStack(spacing: Constants.WorkoutSummary.noDetailsSpacing) {
            Constants.Images.startWorkout
                .resizable()
                .scaledToFit()
                .frame(
                    width: Constants.WorkoutSummary.noDetailsIconSize,
                    height: Constants.WorkoutSummary.noDetailsIconSize
                )

            Text("No details yet")
                .font(Constants.Fonts.h3)

            Text("To add muscle group, description, and rating, click edit.")
                .font(Constants.Fonts.bodyNormal)
                .multilineTextAlignment(.center)

            capsuleButton("Edit", icon: Constants.Images.pencil, action: viewModel.edit)
                .padding(.top, Constants.WorkoutSummary.buttonTopPadding)
        }
        .foregroundStyle(Constants.Colors.black)
        .frame(maxWidth: .infinity)
        .padding(.top, Constants.WorkoutSummary.noDetailsTopPadding)
    }

    @ViewBuilder
    private var details: some View {
        if viewModel.isEditing {
            muscleGroupPicker
        } else if !viewModel.muscleGroups.isEmpty {
            muscleGroupList
        }

        if viewModel.showsDescription {
            DividerLine()

            descriptionSection
        }

        if viewModel.isEditing {
            DividerLine()

            ratingSlider

            capsuleButton("Save", action: viewModel.save)
                .padding(.top, Constants.WorkoutSummary.buttonTopPadding)
        } else if let ratingText = viewModel.ratingText {
            DividerLine()

            ratingStars(ratingText)
        }
    }

    private var muscleGroupPicker: some View {
        VStack(alignment: .leading, spacing: Constants.WorkoutSummary.labelSpacing) {
            Text("Muscle Group")
                .font(Constants.Fonts.f2Regular)
                .foregroundStyle(Constants.Colors.black)

            FlowLayout(spacing: Constants.WorkoutSummary.chipSpacing) {
                ForEach(WorkoutMuscleGroup.allCases, id: \.self) { muscleGroup in
                    Button {
                        viewModel.toggle(muscleGroup)
                    } label: {
                        muscleGroupChip(muscleGroup, isSelected: viewModel.muscleGroups.contains(muscleGroup))
                    }
                }
            }
        }
    }

    private var muscleGroupList: some View {
        FlowLayout(spacing: Constants.WorkoutSummary.chipSpacing) {
            ForEach(viewModel.muscleGroups, id: \.self) { muscleGroup in
                muscleGroupChip(muscleGroup, isSelected: false)
            }
        }
    }

    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: Constants.WorkoutSummary.labelSpacing) {
            Text("Description")
                .font(Constants.Fonts.f2Regular)
                .foregroundStyle(viewModel.isEditing ? Constants.Colors.gray04 : Constants.Colors.black)

            if viewModel.isEditing {
                TextField("", text: $viewModel.description, axis: .vertical)
                    .font(Constants.Fonts.bodyNormal)
                    .foregroundStyle(Constants.Colors.black)
                    .lineLimit(Constants.WorkoutSummary.descriptionLineLimit)
                    .overlay(alignment: .topLeading) {
                        if viewModel.description.isEmpty {
                            Text("How did your workout go? Leave some notes here...")
                                .font(Constants.Fonts.bodyNormal)
                                .foregroundStyle(Constants.Colors.gray03)
                                .allowsHitTesting(false)
                        }
                    }
            } else {
                Text(viewModel.description)
                    .font(Constants.Fonts.bodyNormal)
                    .foregroundStyle(Constants.Colors.black)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var ratingSlider: some View {
        VStack(alignment: .leading, spacing: Constants.WorkoutSummary.ratingSpacing) {
            Text("How satisfied were you with today’s workout?")
                .font(Constants.Fonts.f2Regular)
                .foregroundStyle(Constants.Colors.gray04)
                .lineLimit(1)
                .minimumScaleFactor(Constants.WorkoutSummary.ratingQuestionScale)

            Slider(value: $viewModel.sliderRating, in: viewModel.sliderRange, step: 1)
                .tint(Constants.Colors.yellow)

            HStack(spacing: 0) {
                ForEach(viewModel.ratingLabels.indices, id: \.self) { index in
                    VStack(spacing: Constants.WorkoutSummary.ratingLabelSpacing) {
                        Text("\(index)")
                            .font(Constants.Fonts.bodySemibold)
                            .foregroundStyle(Constants.Colors.gray05)

                        Text(viewModel.ratingLabels[index])
                            .font(Constants.Fonts.labelLight)
                            .foregroundStyle(Constants.Colors.gray05)
                            .lineLimit(1)
                            .minimumScaleFactor(Constants.WorkoutSummary.ratingLabelScale)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
    }

    private func ratingStars(_ ratingText: String) -> some View {
        VStack(spacing: Constants.WorkoutSummary.ratingSpacing) {
            HStack {
                Text("Rating")

                Spacer()

                Text(ratingText)
            }
            .font(Constants.Fonts.f2Regular)
            .foregroundStyle(Constants.Colors.gray04)

            HStack(spacing: Constants.WorkoutSummary.starSpacing) {
                ForEach(viewModel.stars, id: \.self) { star in
                    Constants.Images.star
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: Constants.WorkoutSummary.starSize,
                            height: Constants.WorkoutSummary.starSize
                        )
                        .foregroundStyle(starColor(star))
                }
            }
        }
    }

    // MARK: - Supporting

    private func backTapped() {
        switch viewModel.mode {
        case .create:
            minimize()
        case .edit:
            viewModel.cancelEdit()
        case .view:
            close()
        }
    }

    private func minimize() {
        switch presentation {
        case .pushed:
            dismiss()
        case .workoutCard(_, let onMinimize, _):
            onMinimize()
        }
    }

    private func close() {
        switch presentation {
        case .pushed:
            dismiss()
        case .workoutCard(_, _, let onClose):
            $isSlidingAway.slideAway(then: onClose)
        }
    }

    private func capsuleButton(_ title: String, icon: Image? = nil, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Constants.WorkoutSummary.buttonSpacing) {
                if let icon {
                    icon
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: Constants.WorkoutSummary.buttonIconSize,
                            height: Constants.WorkoutSummary.buttonIconSize
                        )
                }

                Text(title)
                    .font(Constants.Fonts.h2)
            }
            .foregroundStyle(Constants.Colors.black)
            .frame(width: Constants.WorkoutSummary.buttonWidth, height: Constants.WorkoutSummary.buttonHeight)
            .background(Constants.Colors.yellow)
            .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity)
    }

    private func headerIcon(_ image: Image, size: CGFloat) -> some View {
        image
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .foregroundStyle(Constants.Colors.black)
            .frame(width: size, height: size)
    }

    private func muscleGroupChip(_ muscleGroup: WorkoutMuscleGroup, isSelected: Bool) -> some View {
        HStack(spacing: Constants.WorkoutSummary.chipSpacing) {
            muscleGroup.image
                .resizable()
                .scaledToFit()
                .frame(
                    width: Constants.WorkoutSummary.chipIconSize,
                    height: Constants.WorkoutSummary.chipIconSize
                )

            Text(muscleGroup.title)
                .font(Constants.Fonts.labelMedium)
        }
        .foregroundStyle(Constants.Colors.black)
        .padding(.horizontal, Constants.WorkoutSummary.chipHorizontalPadding)
        .padding(.vertical, Constants.WorkoutSummary.chipVerticalPadding)
        .background(chipColor(isSelected: isSelected))
        .clipShape(RoundedRectangle(cornerRadius: Constants.WorkoutSummary.chipCornerRadius))
        .overlay {
            if viewModel.isEditing && !isSelected {
                RoundedRectangle(cornerRadius: Constants.WorkoutSummary.chipCornerRadius)
                    .stroke(Constants.Colors.gray03, lineWidth: Constants.WorkoutSummary.chipBorderWidth)
            }
        }
    }

    private func starColor(_ star: Int) -> Color {
        viewModel.isStarFilled(star) ? Constants.Colors.yellow : Constants.Colors.gray01
    }

    private func chipColor(isSelected: Bool) -> Color {
        if !viewModel.isEditing {
            return Constants.Colors.gray01
        }
        return isSelected ? Constants.Colors.yellow : Constants.Colors.white
    }

    private func infoRow(label: String, value: String) -> some View {
        HStack(spacing: Constants.WorkoutSummary.infoRowSpacing) {
            Text("\(label):")
                .foregroundStyle(Constants.Colors.gray04)

            Text(value)
                .foregroundStyle(Constants.Colors.black)
        }
        .font(Constants.Fonts.f2Regular)
    }

}

extension WorkoutSummaryView {

    enum Presentation {
        case pushed
        case workoutCard(namespace: Namespace.ID, onMinimize: () -> Void, onClose: () -> Void)
    }

}

private extension View {

    @ViewBuilder
    func matchedGeometry(id: String, in namespace: Namespace.ID?) -> some View {
        if let namespace {
            matchedGeometryEffect(id: id, in: namespace)
        } else {
            self
        }
    }

}
