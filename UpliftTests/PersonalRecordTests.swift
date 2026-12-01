//
//  PersonalRecordTests.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/27/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation
import Testing
@testable import Uplift

struct PersonalRecordTests {

    private func entry(_ weight: Double, _ reps: Int, day: Double = 0) -> PersonalRecord.Entry {
        PersonalRecord.Entry(date: Date(timeIntervalSince1970: day * 86_400), reps: reps, weight: weight)
    }

    @Test func picksHeaviestThenMostReps() {
        let record = PersonalRecord(lift: "Bench Press", entries: [entry(225, 1), entry(225, 3), entry(185, 10)])

        #expect(record.best == entry(225, 3))
    }

    @Test func levelsUpAtPlateMilestones() {
        #expect(PersonalRecord.Tier(weight: 95) == .starter)
        #expect(PersonalRecord.Tier(weight: 135) == .onePlate)
        #expect(PersonalRecord.Tier(weight: 250) == .twoPlates)
        #expect(PersonalRecord.Tier(weight: 315) == .threePlates)
    }

    @Test func detectsWhenEntryIsNotANewRecord() {
        let record = PersonalRecord(lift: "Squat", entries: [entry(275, 5)])

        #expect(record.beats(entry(275, 4)))
        #expect(record.beats(entry(275, 5)))
        #expect(!record.beats(entry(275, 6)))
        #expect(!PersonalRecord(lift: "Squat").beats(entry(45, 1)))
    }

    @Test func sortsHistoryByDate() {
        let record = PersonalRecord(lift: "Deadlift", entries: [entry(315, 1, day: 2), entry(275, 1, day: 1)])

        #expect(record.history.map(\.weight) == [275, 315])
    }

    @MainActor @Test func logsNewRecordsAndPersistsThem() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        var day = 0.0
        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults) {
            day += 1
            return Date(timeIntervalSince1970: day * 86_400)
        }

        #expect(viewModel.log(lift: "Bench Press", weight: 185, reps: 5))
        #expect(!viewModel.log(lift: "bench press ", weight: 165, reps: 5))
        #expect(viewModel.log(lift: "Bench Press", weight: 205, reps: 1))
        #expect(!viewModel.log(lift: "Squat", weight: 0, reps: 5))

        let reloaded = PersonalRecordsView.ViewModel(defaults: defaults)
        #expect(reloaded.records.count == 1)
        #expect(reloaded.records.first?.entries.count == 3)
        #expect(reloaded.records.first?.best?.weight == 205)
    }

    @MainActor @Test func readsWeightsInAnyRegion() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults)

        #expect(viewModel.weight(from: "135") == 135)
        #expect(viewModel.weight(from: "inf") == nil)
        #expect(viewModel.weight(from: "99999") == nil)
        #expect(viewModel.weight(from: "0") == nil)
        #expect(viewModel.number(from: "2500") == 2500)
        #expect(!viewModel.log(lift: "  ", weight: 135, reps: 1))
        #expect(!viewModel.log(lift: "Squat", weight: .infinity, reps: 1))
    }

    @MainActor @Test func keepsRecordsPerAccount() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults, account: "abc123")
        viewModel.log(lift: "Squat", weight: 225, reps: 5)

        #expect(PersonalRecordsView.ViewModel(defaults: defaults, account: "xyz789").records.isEmpty)
        #expect(PersonalRecordsView.ViewModel(defaults: defaults, account: "abc123").records.count == 1)
    }

    @Test func loadsRecordsSavedBeforeMuscleGroups() throws {
        let json = #"[{"entries":[],"id":"6F1C1D2E-0B8A-4D33-9E40-6A1B2C3D4E5F","lift":"Squat"}]"#
        let records = try JSONDecoder().decode([PersonalRecord].self, from: Data(json.utf8))

        #expect(records.first?.lift == "Squat")
        #expect(records.first?.muscleGroup == nil)
    }

    @MainActor @Test func keepsLoggingToLiftsWithLongNames() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let longName = String(repeating: "Cable ", count: 9) + "Row"
        let saved = [PersonalRecord(lift: longName)]
        defaults.set(try JSONEncoder().encode(saved), forKey: "\(Constants.UserDefaultsKeys.personalRecords).abc123")
        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults, account: "abc123")

        viewModel.log(lift: longName, weight: 100, reps: 10)
        #expect(viewModel.records.count == 1)
        #expect(viewModel.records.first?.lift == longName)

        let newName = String(repeating: "Machine ", count: 7)
        viewModel.log(lift: newName, weight: 50, reps: 10)
        viewModel.log(lift: newName, weight: 60, reps: 10)
        #expect(viewModel.records.count == 2)
        #expect(viewModel.records.first?.lift == "Machine Machine Machine Machine Machine")
    }

    @MainActor @Test func fillsMuscleGroupsForLiftsSavedBeforeTheCatalog() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let saved = [PersonalRecord(lift: "Bench Press"), PersonalRecord(lift: "Sled Push")]
        defaults.set(try JSONEncoder().encode(saved), forKey: "\(Constants.UserDefaultsKeys.personalRecords).abc123")

        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults, account: "abc123")
        #expect(viewModel.record(named: "Bench Press")?.muscleGroup == .chest)
        #expect(viewModel.record(named: "Sled Push")?.muscleGroup == nil)
    }

    @MainActor @Test func takesNamesAndMuscleGroupsFromTheCatalog() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults, account: "abc123")

        viewModel.log(lift: " squat", weight: 225, reps: 5, muscleGroup: .back)
        #expect(viewModel.records.first?.lift == "Squat")
        #expect(viewModel.records.first?.muscleGroup == .leg)

        viewModel.log(lift: "Landmine Press", weight: 65, reps: 8, muscleGroup: .shoulder)
        viewModel.log(lift: "landmine-press", weight: 70, reps: 8, muscleGroup: .arm)
        #expect(viewModel.records.count == 2)
        #expect(viewModel.record(named: "Landmine  Press")?.muscleGroup == .shoulder)

        let reloaded = PersonalRecordsView.ViewModel(defaults: defaults, account: "abc123")
        #expect(reloaded.record(named: "squat")?.muscleGroup == .leg)
    }

    @Test func filesDeadliftsUnderLegs() {
        #expect(Lift.named("Deadlift")?.muscleGroup == .leg)
        #expect(Lift.named("Sumo Deadlift")?.muscleGroup == .leg)
    }

    @MainActor @Test func keepsOneSetPerLiftEachDay() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        var day = 1.0
        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults) {
            Date(timeIntervalSince1970: day * 86_400)
        }

        #expect(viewModel.log(lift: "Squat", weight: 185, reps: 5))
        #expect(!viewModel.log(lift: "Squat", weight: 165, reps: 5))
        #expect(!viewModel.log(lift: "Squat", weight: 185, reps: 5))
        day = 2
        #expect(viewModel.log(lift: "Squat", weight: 585, reps: 5))
        #expect(!viewModel.log(lift: "Squat", weight: 175, reps: 5))

        let record = try #require(viewModel.records.first)
        #expect(record.entries.count == 2)
        #expect(record.best?.weight == 185)
    }

    @MainActor @Test func describesSetsWithMuscleAndPerHandWeights() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults)

        viewModel.log(lift: "Dumbbell Row", weight: 70, reps: 8)
        viewModel.log(lift: "Sled Push", weight: 270, reps: 1)

        let row = try #require(viewModel.record(named: "Dumbbell Row"))
        let sled = try #require(viewModel.record(named: "Sled Push"))
        #expect(viewModel.subtitle(of: row) == "Back · 70 lb each / 8 reps")
        #expect(viewModel.subtitle(of: sled) == "270 lb / 1 rep")
        #expect(viewModel.deleteMessage(for: sled) == "This deletes the set you logged.")
    }

    @MainActor @Test func reloadsWhenTheAccountChanges() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        var account: String?
        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults, account: account)
        viewModel.log(lift: "Squat", weight: 135, reps: 5)

        account = "abc123"
        viewModel.reload()
        #expect(viewModel.records.isEmpty)

        viewModel.log(lift: "Deadlift", weight: 225, reps: 3)
        let signedIn = PersonalRecordsView.ViewModel(defaults: defaults, account: "abc123")
        #expect(signedIn.records.map(\.lift) == ["Deadlift"])
    }

    @MainActor @Test func keepsUnreadableRecordsInsteadOfOverwritingThem() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let unreadable = Data("not json".utf8)
        defaults.set(unreadable, forKey: "\(Constants.UserDefaultsKeys.personalRecords).abc123")

        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults, account: "abc123")
        viewModel.log(lift: "Squat", weight: 225, reps: 5)

        #expect(defaults.data(forKey: "\(Constants.UserDefaultsKeys.unreadablePersonalRecords).abc123") == unreadable)
        #expect(PersonalRecordsView.ViewModel(defaults: defaults, account: "abc123").records.count == 1)
    }

    @MainActor @Test func describesProgressSinceFirstSet() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        var day = 0.0
        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults) {
            day += 1
            return Date(timeIntervalSince1970: day * 86_400)
        }

        viewModel.log(lift: "Bench Press", weight: 185, reps: 5)
        let single = try #require(viewModel.records.first)
        #expect(viewModel.progressText(of: single) == "Log more sets to see your progress")

        viewModel.log(lift: "Bench Press", weight: 225, reps: 1)
        let record = try #require(viewModel.records.first)
        #expect(viewModel.progressText(of: record).hasPrefix("+40 lb since"))
    }

    @MainActor @Test func rotatesTheCardStack() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults)
        ["Squat", "Bench Press", "Deadlift", "Front Squat"].forEach { viewModel.log(lift: $0, weight: 135, reps: 5) }

        #expect(viewModel.stackedRecords(from: 0).map(\.lift) == ["Front Squat", "Deadlift", "Bench Press"])
        #expect(viewModel.stackedRecords(from: 5).map(\.lift) == ["Deadlift", "Bench Press", "Squat"])
    }

    @MainActor @Test func onlyLongSidewaysSwipesShowTheNextCard() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults)
        let threshold = Constants.PersonalRecords.swipeThreshold
        viewModel.log(lift: "Squat", weight: 135, reps: 5)

        #expect(!viewModel.showsNextCard(after: CGSize(width: threshold + 1, height: 0)))

        viewModel.log(lift: "Deadlift", weight: 135, reps: 5)
        #expect(viewModel.showsNextCard(after: CGSize(width: -(threshold + 1), height: 10)))
        #expect(!viewModel.showsNextCard(after: CGSize(width: threshold - 1, height: 0)))
        #expect(!viewModel.showsNextCard(after: CGSize(width: threshold + 1, height: threshold + 2)))
    }

}
