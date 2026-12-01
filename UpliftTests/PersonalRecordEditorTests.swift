//
//  PersonalRecordEditorTests.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/29/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation
import Testing
@testable import Uplift

@MainActor
struct PersonalRecordEditorTests {

    private final class Clock {
        var day = 1.0
    }

    private let time = Clock()

    private func makeRecords() throws -> PersonalRecordsView.ViewModel {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        return PersonalRecordsView.ViewModel(defaults: defaults) { [time] in
            Date(timeIntervalSince1970: time.day * 86_400)
        }
    }

    private func entry(_ weight: Double, _ reps: Int, day: Double) -> PersonalRecord.Entry {
        PersonalRecord.Entry(date: Date(timeIntervalSince1970: day * 86_400), reps: reps, weight: weight)
    }

    @Test func ranksYourLiftsBeforeTheCatalog() throws {
        let records = try makeRecords()
        records.log(lift: "Hack Squat", weight: 225, reps: 2)
        let editor = PersonalRecordEditor.ViewModel(records: records, lift: "")

        editor.searchText = "squat"
        let names = editor.searchResults.map(\.name)

        #expect(names.prefix(2) == ["Hack Squat", "Squat"])
        #expect(names.filter { $0 == "Hack Squat" }.count == 1)
        #expect(editor.searchResults.first?.detail == "PR 225 lb")
    }

    @Test func findsNicknamesAndShorthands() throws {
        let records = try makeRecords()
        records.log(lift: "Overhead Press", weight: 95, reps: 5)
        let editor = PersonalRecordEditor.ViewModel(records: records, lift: "")

        editor.searchText = "ohp"
        #expect(editor.searchResults.first?.name == "Overhead Press")
        #expect(editor.searchResults.first?.detail == "PR 95 lb")

        editor.searchText = "rdl"
        #expect(editor.searchResults.first?.name == "Romanian Deadlift")

        editor.searchText = "db row"
        #expect(editor.searchResults.first?.name == "Dumbbell Row")

        editor.searchText = "close grip"
        #expect(editor.searchResults.first?.name == "Close-Grip Bench Press")
    }

    @Test func onlyOffersToAddLiftsThatDontExist() throws {
        let editor = PersonalRecordEditor.ViewModel(records: try makeRecords(), lift: "")

        #expect(editor.addTitle == nil)

        editor.searchText = "bench  press "
        #expect(editor.addTitle == nil)

        editor.searchText = "landmine press"
        #expect(editor.addTitle == "Add “Landmine Press”")

        for nickname in ["ohp", "db row", "military press"] {
            editor.searchText = nickname
            #expect(editor.addTitle == nil)
        }

        editor.searchText = "5x5 squat"
        #expect(editor.addTitle == "Add “5x5 Squat”")

        editor.searchText = String(repeating: "a", count: 60)
        #expect(editor.searchText.count == Constants.PersonalRecords.maxNameLength)
    }

    @Test func addsYourOwnLiftWithAnOptionalMuscle() throws {
        let records = try makeRecords()
        let editor = PersonalRecordEditor.ViewModel(records: records, lift: "")
        editor.searchText = "landmine press"
        editor.addNewLift()

        #expect(editor.phase == .chosen(.init(isCustom: true, muscleGroup: nil, name: "Landmine Press")))
        #expect(editor.preview == .firstTime)
        #expect(!editor.canSave)

        editor.pick(.shoulder)
        #expect(editor.phase == .chosen(.init(isCustom: true, muscleGroup: .shoulder, name: "Landmine Press")))
        editor.pick(.shoulder)
        #expect(editor.phase == .chosen(.init(isCustom: true, muscleGroup: nil, name: "Landmine Press")))

        editor.weightText = "65"
        #expect(editor.save())
        #expect(records.record(named: "Landmine Press")?.muscleGroup == nil)
    }

    @Test func prefillsLastSetAndPreviewsTheSave() throws {
        let records = try makeRecords()
        records.log(lift: "Bench Press", weight: 225, reps: 2)
        time.day = 2
        records.log(lift: "Bench Press", weight: 205, reps: 5)
        time.day = 3

        let editor = PersonalRecordEditor.ViewModel(records: records, lift: "bench press")
        #expect(editor.weightText == "205")
        #expect(editor.reps == 5)
        #expect(editor.preview == .belowRecord(last: entry(205, 5, day: 2), best: entry(225, 2, day: 1)))
        #expect(editor.saveTitle == "Save")

        editor.weightText = "230"
        editor.reps = 2
        #expect(editor.preview == .newRecord(best: entry(225, 2, day: 1), today: nil))
        #expect(editor.saveTitle == "Save PR")

        editor.weightText = "400"
        #expect(editor.preview == .typo(over: 175, today: nil))
        #expect(editor.canSave)

        editor.weightText = "2500"
        #expect(editor.preview == .overMax)
        #expect(!editor.canSave)
    }

    @Test func warnsWhenSavingReplacesTodaysSet() throws {
        let records = try makeRecords()
        records.log(lift: "Squat", weight: 185, reps: 3)
        time.day = 2
        records.log(lift: "Squat", weight: 175, reps: 5)

        let editor = PersonalRecordEditor.ViewModel(records: records, lift: "Squat")
        #expect(editor.preview == .replacesToday(entry(175, 5, day: 2)))

        editor.weightText = "190"
        #expect(editor.preview == .newRecord(best: entry(185, 3, day: 1), today: entry(175, 5, day: 2)))
        #expect(editor.detail(for: try #require(editor.preview)) == "Replaces today's 175 lb / 5 reps")

        editor.weightText = "585"
        #expect(editor.preview == .typo(over: 400, today: entry(175, 5, day: 2)))
    }

    @Test func opensTheMuscleItIsGiven() throws {
        let editor = PersonalRecordEditor.ViewModel(records: try makeRecords(), lift: "", expandedGroup: .back)

        #expect(editor.expandedGroup == .back)
        #expect(editor.phase == .searching)
    }

    @Test func stepsWeightAndRepsWithinLimits() throws {
        let editor = PersonalRecordEditor.ViewModel(records: try makeRecords(), lift: "Squat")

        editor.stepWeight(by: 1)
        #expect(editor.weightText == "5")
        editor.stepWeight(by: -1)
        #expect(editor.weightText.isEmpty)
        editor.stepWeight(by: -1)
        #expect(editor.weightText.isEmpty)

        editor.weightText = "1998"
        editor.stepWeight(by: 1)
        #expect(editor.weightText == "2000")

        editor.stepReps(by: -1)
        #expect(editor.reps == 1)
        editor.stepReps(by: 2)
        #expect(editor.reps == 3)
    }

}
