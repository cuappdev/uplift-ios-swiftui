//
//  PersonalRecordEditorViewModel.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/29/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

extension PersonalRecordEditor {

    @MainActor
    class ViewModel: ObservableObject {

        // MARK: - Types

        struct Choice: Equatable {
            let isCustom: Bool
            var muscleGroup: WorkoutMuscleGroup?
            let name: String
        }

        enum Phase: Equatable {
            case chosen(Choice)
            case searching
        }

        struct Row: Hashable, Identifiable {
            let detail: String
            let muscleGroup: WorkoutMuscleGroup?
            let name: String

            var id: String { name }
        }

        // MARK: - Properties

        @Published var expandedGroup: WorkoutMuscleGroup?
        @Published private(set) var phase = Phase.searching
        @Published var reps = 1
        @Published var searchText = "" {
            didSet {
                if searchText.count > Constants.PersonalRecords.maxNameLength {
                    searchText = String(searchText.prefix(Constants.PersonalRecords.maxNameLength))
                }
            }
        }
        @Published var weightText = ""

        let records: PersonalRecordsView.ViewModel

        // MARK: - Init

        init(records: PersonalRecordsView.ViewModel, lift: String) {
            self.records = records
            if !Lift.key(for: lift).isEmpty {
                choose(lift)
            }
        }

        // MARK: - Choosing

        func choose(_ name: String) {
            let record = records.record(named: name)
            let lift = Lift.named(name)
            let choice = Choice(
                isCustom: record == nil && lift == nil,
                muscleGroup: record?.muscleGroup ?? lift?.muscleGroup,
                name: record?.lift ?? lift?.name ?? records.displayName(for: name)
            )

            let last = record?.history.last
            weightText = last.map { format($0.weight) } ?? ""
            reps = last?.reps ?? 1
            phase = .chosen(choice)
        }

        func addNewLift() {
            choose(newLiftName)
        }

        func clearChoice() {
            phase = .searching
        }

        func pick(_ muscleGroup: WorkoutMuscleGroup) {
            guard case .chosen(var choice) = phase, choice.isCustom else { return }
            choice.muscleGroup = choice.muscleGroup == muscleGroup ? nil : muscleGroup
            phase = .chosen(choice)
        }

        func toggle(_ muscleGroup: WorkoutMuscleGroup) {
            expandedGroup = expandedGroup == muscleGroup ? nil : muscleGroup
        }

        // MARK: - Browsing

        var muscleGroups: [WorkoutMuscleGroup] {
            WorkoutMuscleGroup.allCases.sorted { $0.title < $1.title }
        }

        var yourLifts: [Row] {
            records.records.map(row(for:))
        }

        func lifts(in muscleGroup: WorkoutMuscleGroup) -> [String] {
            Lift.catalog.filter { $0.muscleGroup == muscleGroup }.map(\.name)
        }

        func sectionTitle(for muscleGroup: WorkoutMuscleGroup) -> String {
            muscleGroup.title.uppercased()
        }

        // MARK: - Searching

        var isSearching: Bool {
            !query.isEmpty
        }

        var searchResults: [Row] {
            let yours = records.records
                .compactMap { record in rank(record.lift).map { ($0, row(for: record)) } }
            let yourKeys = Set(records.records.map { Lift.key(for: $0.lift) })
            let catalog = Lift.catalog
                .filter { !yourKeys.contains(Lift.key(for: $0.name)) }
                .compactMap { lift in rank(lift.name, nicknames: lift.nicknames).map { ($0, row(for: lift)) } }

            let byRank: ((Int, Row), (Int, Row)) -> Bool = { $0.0 < $1.0 }
            return (yours.sorted(by: byRank) + catalog.sorted(by: byRank)).map(\.1)
        }

        var addTitle: String? {
            let key = Lift.key(for: query)
            guard !key.isEmpty, !searchResults.contains(where: { Lift.key(for: $0.name) == key }) else { return nil }
            return "Add “\(newLiftName)”"
        }

        private var query: String {
            records.displayName(for: searchText.replacingOccurrences(of: "-", with: " ")).lowercased()
        }

        private var newLiftName: String {
            let name = records.displayName(for: searchText)
            return name == name.lowercased() ? name.capitalized : name
        }

        // exact, then starts with, then a word starts with, then nicknames, then anywhere
        private func rank(_ name: String, nicknames: [String] = []) -> Int? {
            let name = name.lowercased().replacingOccurrences(of: "-", with: " ")
            let query = self.query.split(separator: " ")
                .map { Constants.PersonalRecords.shorthands[String($0)] ?? String($0) }
                .joined(separator: " ")

            if name == query { return 0 }
            if name.hasPrefix(query) { return 1 }
            if name.split(separator: " ").contains(where: { $0.hasPrefix(query) }) { return 2 }
            if nicknames.contains(where: { $0.hasPrefix(query) }) { return 3 }
            if name.contains(query) { return 4 }
            return nil
        }

        // MARK: - Helpers

        func icon(for row: Row) -> Image {
            records.icon(for: row.muscleGroup)
        }

        func icon(for choice: Choice) -> Image {
            records.icon(for: choice.muscleGroup)
        }

        func muscleText(for choice: Choice) -> String? {
            choice.muscleGroup?.title ?? (choice.isCustom ? "No muscle picked" : nil)
        }

        func unit(for choice: Choice) -> String {
            records.unit(for: choice.name)
        }

        private func row(for record: PersonalRecord) -> Row {
            let best = record.best.map { "PR \(records.weightText($0.weight, lift: record.lift))" }
            return Row(detail: best ?? "", muscleGroup: record.muscleGroup, name: record.lift)
        }

        private func row(for lift: Lift) -> Row {
            Row(detail: "", muscleGroup: lift.muscleGroup, name: lift.name)
        }

        private func format(_ weight: Double) -> String {
            weight.formatted(.number.grouping(.never))
        }

    }

}
