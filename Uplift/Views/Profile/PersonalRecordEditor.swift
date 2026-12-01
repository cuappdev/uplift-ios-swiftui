//
//  PersonalRecordEditor.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/27/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

struct PersonalRecordEditor: View {

    // MARK: - Types

    struct Request: Identifiable {
        let id = UUID()
        let lift: String
    }

    // MARK: - Properties

    @Environment(\.dismiss) private var dismiss
    @FocusState private var isWeightFocused: Bool
    @StateObject private var viewModel: ViewModel

    // MARK: - Init

    init(viewModel: PersonalRecordsView.ViewModel, lift: String, expandedGroup: WorkoutMuscleGroup? = nil) {
        _viewModel = StateObject(wrappedValue: ViewModel(records: viewModel, lift: lift, expandedGroup: expandedGroup))
    }

    // MARK: - UI

    var body: some View {
        VStack(spacing: 0) {
            header

            switch viewModel.phase {
            case .searching:
                LiftSearchList(viewModel: viewModel)
            case .chosen(let choice):
                setForm(choice)
            }
        }
        .background(Constants.Colors.white)
    }

    private var header: some View {
        ZStack {
            Text("Log a Lift")
                .font(Constants.Fonts.h2)
                .foregroundStyle(Constants.Colors.black)

            HStack {
                Button {
                    dismiss()
                } label: {
                    Constants.Images.chevronDown
                        .resizable()
                        .scaledToFit()
                        .frame(
                            width: Constants.PushedScreen.backButtonSize,
                            height: Constants.PushedScreen.backButtonSize
                        )
                        .foregroundStyle(Constants.Colors.black)
                }
                .accessibilityLabel("Close")

                Spacer()
            }
        }
        .padding(.horizontal, Constants.Padding.homeHorizontal)
        .padding(.vertical, Constants.PersonalRecords.headerPadding)
        .overlay(alignment: .bottom) {
            DividerLine()
        }
    }

    private func setForm(_ choice: ViewModel.Choice) -> some View {
        VStack(spacing: 0) {
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: Constants.PersonalRecords.editorSpacing) {
                    liftRow(choice)

                    DividerLine()

                    if let preview = viewModel.preview {
                        previewBox(preview)
                    }

                    if choice.isCustom {
                        muscleChips(selected: choice.muscleGroup)
                    }

                    weightSection(choice)
                    repsSection
                }
                .padding(.horizontal, Constants.Padding.homeHorizontal)
                .padding(.vertical, Constants.PersonalRecords.editorSpacing)
            }
            .scrollDismissesKeyboard(.interactively)
            .onTapGesture {
                isWeightFocused = false
            }

            saveButton
        }
    }

    private func liftRow(_ choice: ViewModel.Choice) -> some View {
        HStack(spacing: Constants.Friends.rowSpacing) {
            viewModel.icon(for: choice)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: Constants.PersonalRecords.rowIconSize, height: Constants.PersonalRecords.rowIconSize)
                .foregroundStyle(Constants.Colors.black)

            VStack(alignment: .leading, spacing: Constants.Friends.labelSpacing) {
                Text(choice.name)
                    .font(Constants.Fonts.h3)
                    .foregroundStyle(Constants.Colors.black)

                if let muscleText = viewModel.muscleText(for: choice) {
                    Text(muscleText)
                        .font(Constants.Fonts.labelNormal)
                        .foregroundStyle(Constants.Colors.gray04)
                }
            }

            Spacer()

            Button {
                viewModel.clearChoice()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(Constants.Fonts.h2)
                    .foregroundStyle(Constants.Colors.gray03)
            }
            .accessibilityLabel("Change lift")
        }
    }

    private func previewBox(_ preview: ViewModel.Preview) -> some View {
        HStack(alignment: .top, spacing: Constants.Friends.rowSpacing) {
            if viewModel.isWarning(preview) {
                Constants.Images.warning
                    .resizable()
                    .scaledToFit()
                    .frame(width: Constants.Friends.iconSize, height: Constants.Friends.iconSize)
            }

            VStack(alignment: .leading, spacing: Constants.Achievements.textSpacing) {
                Text(viewModel.title(for: preview))
                    .font(Constants.Fonts.h3)
                    .foregroundStyle(Constants.Colors.black)

                Text(viewModel.detail(for: preview))
                    .font(Constants.Fonts.labelNormal)
                    .foregroundStyle(Constants.Colors.gray04)
            }

            Spacer(minLength: 0)
        }
        .padding(Constants.Achievements.cardPadding)
        .background(viewModel.isRecord(preview) ? Constants.Colors.lightYellow : Constants.Colors.gray00)
        .clipShape(RoundedRectangle(cornerRadius: Constants.Achievements.cardCornerRadius))
        .accessibilityElement(children: .combine)
    }

    private func muscleChips(selected: WorkoutMuscleGroup?) -> some View {
        VStack(alignment: .leading, spacing: Constants.PersonalRecords.fieldSpacing) {
            HStack(spacing: Constants.PersonalRecords.chipSpacing) {
                label("Which muscle?")

                Text("Optional")
                    .font(Constants.Fonts.labelNormal)
                    .foregroundStyle(Constants.Colors.gray03)
            }

            FlowLayout(spacing: Constants.PersonalRecords.chipSpacing) {
                ForEach(viewModel.muscleGroups, id: \.self) { muscleGroup in
                    Button {
                        viewModel.pick(muscleGroup)
                    } label: {
                        muscleChip(muscleGroup, isSelected: muscleGroup == selected)
                    }
                    .accessibilityAddTraits(muscleGroup == selected ? .isSelected : [])
                }
            }
        }
    }

    private func weightSection(_ choice: ViewModel.Choice) -> some View {
        VStack(alignment: .leading, spacing: Constants.PersonalRecords.fieldSpacing) {
            label("Weight")

            HStack {
                stepButton("minus", label: "Less weight") {
                    viewModel.stepWeight(by: -1)
                }

                Spacer()

                HStack(alignment: .firstTextBaseline, spacing: Constants.PersonalRecords.underlinePadding) {
                    TextField("0", text: $viewModel.weightText)
                        .font(Constants.Fonts.picker)
                        .foregroundStyle(Constants.Colors.black)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.center)
                        .focused($isWeightFocused)
                        .fixedSize()
                        .accessibilityLabel("Weight in \(viewModel.unit(for: choice))")

                    Text(viewModel.unit(for: choice))
                        .font(Constants.Fonts.f3)
                        .foregroundStyle(Constants.Colors.gray04)
                }
                .frame(minWidth: Constants.PersonalRecords.weightFieldWidth)
                .padding(.bottom, Constants.PersonalRecords.underlinePadding)
                .overlay(alignment: .bottom) {
                    underline
                }

                Spacer()

                stepButton("plus", label: "More weight") {
                    viewModel.stepWeight(by: 1)
                }
            }
        }
    }

    private var repsSection: some View {
        VStack(alignment: .leading, spacing: Constants.PersonalRecords.fieldSpacing) {
            label("Reps")

            HStack {
                stepButton("minus", label: "Fewer reps") {
                    viewModel.stepReps(by: -1)
                }

                Spacer()

                Text("\(viewModel.reps)")
                    .font(Constants.Fonts.picker)
                    .foregroundStyle(Constants.Colors.black)
                    .monospacedDigit()
                    .frame(width: Constants.PersonalRecords.weightFieldWidth)
                    .accessibilityLabel("\(viewModel.reps) reps")

                Spacer()

                stepButton("plus", label: "More reps") {
                    viewModel.stepReps(by: 1)
                }
            }
        }
    }

    private var saveButton: some View {
        Button {
            if viewModel.save() {
                dismiss()
            }
        } label: {
            Text(viewModel.saveTitle)
                .font(Constants.Fonts.h2)
                .foregroundStyle(Constants.Colors.black)
                .frame(width: Constants.PersonalRecords.saveWidth)
                .padding(.vertical, Constants.PersonalRecords.saveVerticalPadding)
                .background(viewModel.canSave ? Constants.Colors.yellow : Constants.Colors.gray01)
                .clipShape(Capsule())
                .upliftShadow(Constants.Shadows.smallLight)
        }
        .disabled(!viewModel.canSave)
        .padding(.bottom, Constants.PersonalRecords.editorSpacing)
    }

    // MARK: - Supporting

    private func label(_ text: String) -> some View {
        Text(text)
            .font(Constants.Fonts.f2Regular)
            .foregroundStyle(Constants.Colors.gray04)
    }

    private var underline: some View {
        Rectangle()
            .fill(Constants.Colors.gray02)
            .frame(height: Constants.PersonalRecords.fieldBorderWidth)
    }

    private func muscleChip(_ muscleGroup: WorkoutMuscleGroup, isSelected: Bool) -> some View {
        HStack(spacing: Constants.PersonalRecords.underlinePadding) {
            muscleGroup.image
                .resizable()
                .scaledToFit()
                .frame(width: Constants.PersonalRecords.chipIconSize, height: Constants.PersonalRecords.chipIconSize)

            Text(muscleGroup.title)
                .font(Constants.Fonts.labelMedium)
        }
        .foregroundStyle(Constants.Colors.black)
        .padding(.horizontal, Constants.PersonalRecords.chipHorizontalPadding)
        .padding(.vertical, Constants.PersonalRecords.chipVerticalPadding)
        .background(isSelected ? Constants.Colors.yellow : Constants.Colors.white)
        .clipShape(RoundedRectangle(cornerRadius: Constants.PersonalRecords.chipCornerRadius))
        .overlay {
            if !isSelected {
                RoundedRectangle(cornerRadius: Constants.PersonalRecords.chipCornerRadius)
                    .stroke(Constants.Colors.gray03, lineWidth: Constants.PersonalRecords.fieldBorderWidth)
            }
        }
    }

    private func stepButton(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(Constants.Fonts.h3)
                .foregroundStyle(Constants.Colors.black)
                .frame(width: Constants.PersonalRecords.stepSize, height: Constants.PersonalRecords.stepSize)
                .overlay {
                    Circle()
                        .stroke(Constants.Colors.gray04, lineWidth: Constants.PersonalRecords.fieldBorderWidth)
                }
        }
        .accessibilityLabel(label)
    }

}
