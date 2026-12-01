//
//  PersonalRecordsView.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/28/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

struct PersonalRecordsView: View {

    // MARK: - Properties

    @ObservedObject var viewModel: ViewModel
    @State private var editorRequest: PersonalRecordEditor.Request?
    @State private var recordToDelete: PersonalRecord?

    // MARK: - UI

    var body: some View {
        VStack(spacing: 0) {
            content
            logButton
        }
        .pushedScreen(title: "My PRs")
        .personalRecordCelebration(viewModel)
        .fullScreenCover(item: $editorRequest) { request in
            PersonalRecordEditor(viewModel: viewModel, lift: request.lift)
        }
        .alert(
            recordToDelete.map(viewModel.deleteTitle) ?? "",
            isPresented: isDeleting,
            presenting: recordToDelete
        ) { record in
            Button("Delete", role: .destructive) {
                viewModel.delete(record)
            }

            Button("Cancel", role: .cancel) {}
        } message: { record in
            Text(viewModel.deleteMessage(for: record))
        }
    }

    private var isDeleting: Binding<Bool> {
        Binding {
            recordToDelete != nil
        } set: { isShown in
            if !isShown {
                recordToDelete = nil
            }
        }
    }

    private var logButton: some View {
        Button {
            openEditor(lift: "")
        } label: {
            Label("Log a Lift", systemImage: "plus")
                .font(Constants.Fonts.h2)
                .foregroundStyle(Constants.Colors.black)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Constants.PersonalRecords.saveVerticalPadding)
                .background(Constants.Colors.yellow)
                .clipShape(Capsule())
        }
        .padding(Constants.Padding.homeHorizontal)
    }

    private func openEditor(lift: String) {
        editorRequest = PersonalRecordEditor.Request(lift: lift)
    }

    @ViewBuilder
    private var content: some View {
        if viewModel.records.isEmpty {
            emptyState
        } else {
            List {
                ForEach(viewModel.records) { record in
                    Button {
                        openEditor(lift: record.lift)
                    } label: {
                        recordRow(record)
                    }
                    .listRowSeparator(.hidden)
                    .swipeActions {
                        Button {
                            recordToDelete = record
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        .tint(Constants.Colors.red)
                    }
                }
            }
            .listStyle(.plain)
        }
    }

    private var emptyState: some View {
        VStack(spacing: Constants.PersonalRecords.emptySpacing) {
            Spacer()

            Image(systemName: "dumbbell.fill")
                .resizable()
                .scaledToFit()
                .frame(width: Constants.PersonalRecords.emptyIconSize, height: Constants.PersonalRecords.emptyIconSize)
                .foregroundStyle(Constants.Colors.gray02)

            Text("No lifts yet")
                .font(Constants.Fonts.h2)
                .foregroundStyle(Constants.Colors.black)

            Text("Log your top set each day and watch your card level up.")
                .font(Constants.Fonts.bodyNormal)
                .foregroundStyle(Constants.Colors.gray04)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding(.horizontal, Constants.Padding.homeHorizontal)
    }

    private func recordRow(_ record: PersonalRecord) -> some View {
        HStack(spacing: Constants.Friends.rowSpacing) {
            viewModel.icon(for: record.muscleGroup)
                .renderingMode(.template)
                .resizable()
                .scaledToFit()
                .frame(width: Constants.PersonalRecords.rowIconSize, height: Constants.PersonalRecords.rowIconSize)
                .foregroundStyle(Constants.Colors.black)

            VStack(alignment: .leading, spacing: Constants.Friends.labelSpacing) {
                Text(record.lift)
                    .font(Constants.Fonts.h3)
                    .foregroundStyle(Constants.Colors.black)

                Text(viewModel.subtitle(of: record))
                    .font(Constants.Fonts.labelNormal)
                    .foregroundStyle(Constants.Colors.gray04)
            }

            Spacer()

            if let best = record.best {
                Text(viewModel.dateText(of: best))
                    .font(Constants.Fonts.labelNormal)
                    .foregroundStyle(Constants.Colors.gray03)
            }
        }
        .padding(.vertical, Constants.PersonalRecords.rowPadding)
    }

}
