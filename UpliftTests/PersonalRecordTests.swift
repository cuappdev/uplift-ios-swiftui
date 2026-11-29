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
        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults)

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
        #expect(!viewModel.canLog(lift: "  ", weightText: "135"))
        #expect(viewModel.canLog(lift: "Squat", weightText: "135"))
        #expect(!viewModel.log(lift: "Squat", weight: .infinity, reps: 1))
    }

    @MainActor @Test func keepsRecordsPerAccount() throws {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        let viewModel = PersonalRecordsView.ViewModel(defaults: defaults, account: "abc123")
        viewModel.log(lift: "Squat", weight: 225, reps: 5)

        #expect(PersonalRecordsView.ViewModel(defaults: defaults, account: "xyz789").records.isEmpty)
        #expect(PersonalRecordsView.ViewModel(defaults: defaults, account: "abc123").records.count == 1)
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
        ["Squat", "Bench Press", "Deadlift", "Pull Up"].forEach { viewModel.log(lift: $0, weight: 135, reps: 5) }

        #expect(viewModel.stackedRecords(from: 0).map(\.lift) == ["Pull Up", "Deadlift", "Bench Press"])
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
