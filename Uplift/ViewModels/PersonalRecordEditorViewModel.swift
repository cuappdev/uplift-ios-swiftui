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

        enum Preview: Equatable {
            case belowRecord(last: PersonalRecord.Entry, best: PersonalRecord.Entry)
            case firstTime
            case newRecord(best: PersonalRecord.Entry, today: PersonalRecord.Entry?)
            case overMax
            case replacesToday(PersonalRecord.Entry)
            case typo(over: Double, today: PersonalRecord.Entry?)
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
                .compactMap { record in
                    let nicknames = Lift.named(record.lift)?.nicknames ?? []
                    return rank(record.lift, nicknames: nicknames).map { ($0, row(for: record)) }
                }
            let yourKeys = Set(records.records.map { Lift.key(for: $0.lift) })
            let catalog = Lift.catalog
                .filter { !yourKeys.contains(Lift.key(for: $0.name)) }
                .compactMap { lift in rank(lift.name, nicknames: lift.nicknames).map { ($0, row(for: lift)) } }

            let byRank: ((Int, Row), (Int, Row)) -> Bool = { $0.0 < $1.0 }
            return (yours.sorted(by: byRank) + catalog.sorted(by: byRank)).map(\.1)
        }

        var addTitle: String? {
            let keys = [Lift.key(for: query), Lift.key(for: expandedQuery)]
            guard !keys[0].isEmpty else { return nil }

            let isExisting = searchResults.contains { row in
                keys.contains(Lift.key(for: row.name)) || Lift.named(row.name)?.nicknames.contains(query) == true
            }
            return isExisting ? nil : "Add “\(newLiftName)”"
        }

        private var query: String {
            records.displayName(for: searchText.replacingOccurrences(of: "-", with: " ")).lowercased()
        }

        private var expandedQuery: String {
            query.split(separator: " ")
                .map { Constants.PersonalRecords.shorthands[String($0)] ?? String($0) }
                .joined(separator: " ")
        }

        private var newLiftName: String {
            let name = records.displayName(for: searchText)
            guard name == name.lowercased() else { return name }

            // only the first letter of each word, so "5x5 squat" doesn't become "5X5 Squat"
            return name.split(separator: " ").map { $0.prefix(1).uppercased() + $0.dropFirst() }.joined(separator: " ")
        }

        // exact, then starts with, then a word starts with, then nicknames, then anywhere
        private func rank(_ name: String, nicknames: [String] = []) -> Int? {
            let name = name.lowercased().replacingOccurrences(of: "-", with: " ")
            let query = expandedQuery

            if name == query { return 0 }
            if name.hasPrefix(query) { return 1 }
            if name.split(separator: " ").contains(where: { $0.hasPrefix(query) }) { return 2 }
            if nicknames.contains(where: { $0.hasPrefix(query) }) { return 3 }
            if name.contains(query) { return 4 }
            return nil
        }

        // MARK: - Logging

        var preview: Preview? {
            guard case .chosen(let choice) = phase else { return nil }

            let typed = records.number(from: weightText)
            if let typed, typed > Constants.PersonalRecords.maxWeight { return .overMax }

            let entries = records.record(named: choice.name)?.entries ?? []
            let today = entries.first(where: records.isToday)
            let earlier = PersonalRecord(lift: choice.name, entries: entries.filter { !records.isToday($0) })
            guard let best = earlier.best, let last = earlier.history.last else {
                return today.map(Preview.replacesToday) ?? .firstTime
            }

            if let typed, isTypo(typed, best: best.weight) {
                return .typo(over: typed - best.weight, today: today)
            }
            if let weight = records.weight(from: weightText),
               !earlier.beats(PersonalRecord.Entry(date: .now, reps: reps, weight: weight)) {
                return .newRecord(best: best, today: today)
            }
            return today.map(Preview.replacesToday) ?? .belowRecord(last: last, best: best)
        }

        var canSave: Bool {
            guard case .chosen = phase else { return false }
            return records.weight(from: weightText) != nil && reps > 0
        }

        var saveTitle: String {
            if case .newRecord = preview { return "Save PR" }
            return "Save"
        }

        @discardableResult
        func save() -> Bool {
            guard case .chosen(let choice) = phase, let weight = records.weight(from: weightText) else { return false }

            records.log(lift: choice.name, weight: weight, reps: reps, muscleGroup: choice.muscleGroup)
            return true
        }

        func stepWeight(by steps: Int) {
            let weight = (records.number(from: weightText) ?? 0) + Double(steps) * Constants.PersonalRecords.weightStep
            let clamped = min(max(weight, 0), Constants.PersonalRecords.maxWeight)
            weightText = clamped > 0 ? format(clamped) : ""
        }

        func stepReps(by steps: Int) {
            reps = max(1, reps + steps)
        }

        // MARK: - Helpers

        func title(for preview: Preview) -> String {
            switch preview {
            case .belowRecord(let last, _):
                return "Last time \(setText(last)) · \(last.date.formatted(.dateTime.month(.abbreviated).day()))"
            case .firstTime:
                return "First time logging this"
            case .newRecord(let best, _):
                return "New PR · \(gainText(over: best))"
            case .overMax:
                return "That's over \(Constants.PersonalRecords.maxWeight.formatted()) lb"
            case .replacesToday(let entry):
                return "Today \(setText(entry))"
            case .typo(let over, _):
                return "That's \(over.formatted()) lb over your PR"
            }
        }

        func detail(for preview: Preview) -> String {
            switch preview {
            case .belowRecord(_, let best), .newRecord(let best, nil):
                return "Your PR is \(setText(best))"
            case .newRecord(_, let today?):
                return "Replaces today's \(setText(today))"
            case .firstTime:
                return "It'll be your first PR."
            case .overMax:
                return "Check the weight to save"
            case .replacesToday:
                return "Saving replaces today's set"
            case .typo(_, nil):
                return "Double check the weight before saving"
            case .typo(_, let today?):
                return "Double check the weight. Saving replaces today's \(setText(today))"
            }
        }

        func isWarning(_ preview: Preview) -> Bool {
            switch preview {
            case .overMax, .typo:
                return true
            default:
                return false
            }
        }

        func isRecord(_ preview: Preview) -> Bool {
            if case .newRecord = preview { return true }
            return false
        }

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

        private func isTypo(_ weight: Double, best: Double) -> Bool {
            weight >= best * Constants.PersonalRecords.typoRatio
                && weight >= best + Constants.PersonalRecords.typoMargin
        }

        private func gainText(over best: PersonalRecord.Entry) -> String {
            let weight = records.weight(from: weightText) ?? 0
            guard weight == best.weight else { return "+\((weight - best.weight).formatted()) lb" }

            let gain = reps - best.reps
            return "+\(gain) rep\(gain == 1 ? "" : "s")"
        }

        private func setText(_ entry: PersonalRecord.Entry) -> String {
            guard case .chosen(let choice) = phase else { return "" }
            return records.setText(of: entry, lift: choice.name)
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
