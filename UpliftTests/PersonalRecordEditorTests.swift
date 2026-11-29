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

    private func makeRecords() throws -> PersonalRecordsView.ViewModel {
        let defaults = try #require(UserDefaults(suiteName: UUID().uuidString))
        return PersonalRecordsView.ViewModel(defaults: defaults)
    }

    @Test func ranksYourLiftsBeforeTheCatalog() throws {
        let records = try makeRecords()
        records.log(lift: "Bench Press", weight: 225, reps: 2)
        let editor = PersonalRecordEditor.ViewModel(records: records, lift: "")

        editor.searchText = "press"
        let names = editor.searchResults.map(\.name)

        #expect(names.first == "Bench Press")
        #expect(names.filter { $0 == "Bench Press" }.count == 1)
        #expect(names.contains("Leg Press"))
        #expect(editor.searchResults.first?.detail == "PR 225 lb")
    }

    @Test func findsNicknamesAndShorthands() throws {
        let editor = PersonalRecordEditor.ViewModel(records: try makeRecords(), lift: "")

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

        editor.searchText = String(repeating: "a", count: 60)
        #expect(editor.searchText.count == Constants.PersonalRecords.maxNameLength)
    }

}
