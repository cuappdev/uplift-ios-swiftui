//
//  WorkoutSummaryTests.swift
//  UpliftTests
//
//  Created by Anatoli Monsalve on 11/29/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation
import Testing
@testable import Uplift

@MainActor
struct WorkoutSummaryTests {

    private let start = Calendar.current.date(from: DateComponents(year: 2024, month: 3, day: 29, hour: 18))!

    private func makeStore(account: String = "abc123") -> WorkoutSummaryStore {
        WorkoutSummaryStore(defaults: makeDefaults(), account: { account })
    }

    private func makeDefaults() -> UserDefaults {
        UserDefaults(suiteName: "WorkoutSummaryTests.\(UUID().uuidString)")!
    }

    private func makeSummary(duration: TimeInterval = 2715, isAutoLogged: Bool = false) -> WorkoutSummary {
        WorkoutSummary(
            activeWorkout: ActiveWorkout(
                gymName: "Helen Newman Hall",
                closeTime: nil,
                workoutId: "1",
                startDate: start
            ),
            endDate: start.addingTimeInterval(duration),
            isAutoLogged: isAutoLogged
        )
    }

    private func makeWorkout(id: String) -> Workout {
        Workout(id: id, userId: 1, workoutTime: "2024-03-29T18:00:00-04:00", facilityId: 1, gymName: "Teagle")
    }

    // MARK: - Model

    @Test("a new summary is named after its day & has no details")
    func newSummary() {
        let summary = makeSummary()

        #expect(summary.title == "Mar 29 Workout")
        #expect(summary.workoutId == "1")
        #expect(!summary.hasDetails)
    }

    @Test("a backend workout becomes an auto logged summary w/o an end time")
    func summaryFromWorkout() throws {
        let workout = Workout(
            id: "7",
            userId: 1,
            workoutTime: "2024-03-29T18:00:00-04:00",
            facilityId: 1,
            gymName: "Teagle"
        )

        let summary = try #require(WorkoutSummary(workout: workout))

        #expect(summary.workoutId == "7")
        #expect(summary.isAutoLogged)
        #expect(summary.endDate == nil)
    }

    // MARK: - View Model

    @Test("finished workouts open the save form, auto logged & detailed ones open the summary")
    func startingMode() {
        var detailed = makeSummary()
        detailed.rating = 3

        let finished = WorkoutSummaryView.ViewModel(summary: makeSummary(), store: makeStore())
        let autoLogged = WorkoutSummaryView.ViewModel(summary: makeSummary(isAutoLogged: true), store: makeStore())
        let saved = WorkoutSummaryView.ViewModel(summary: detailed, store: makeStore())

        #expect(finished.mode == .create)
        #expect(autoLogged.mode == .view)
        #expect(saved.mode == .view)
    }

    @Test("muscle groups toggle on & off in the design's order")
    func togglesMuscleGroups() {
        let viewModel = WorkoutSummaryView.ViewModel(summary: makeSummary(), store: makeStore())

        viewModel.toggle(.shoulder)
        viewModel.toggle(.arm)
        viewModel.toggle(.back)
        #expect(viewModel.muscleGroups == [.arm, .back, .shoulder])

        viewModel.toggle(.arm)
        #expect(viewModel.muscleGroups == [.back, .shoulder])
    }

    @Test("saving stores the details & shows the summary")
    func savesToStore() throws {
        let store = makeStore()
        let viewModel = WorkoutSummaryView.ViewModel(summary: makeSummary(), store: store)

        viewModel.description = "Leg day"
        viewModel.rating = 4
        viewModel.toggle(.leg)
        viewModel.save()

        let saved = try #require(store.summary(for: "1"))
        #expect(viewModel.mode == .view)
        #expect(saved.description == "Leg day")
        #expect(saved.rating == 4)
        #expect(saved.muscleGroups == [.leg])
    }

    @Test("saving w/o moving the slider keeps the 0 it shows")
    func savesUntouchedRating() {
        let viewModel = WorkoutSummaryView.ViewModel(summary: makeSummary(), store: makeStore())

        viewModel.save()

        #expect(viewModel.summary.rating == 0)
        #expect(viewModel.ratingText == "0 · Off day")
    }

    @Test("log a lift only shows on today's saved summary")
    func logsLiftsOnlyForToday() {
        let sameDay = { [start] in start.addingTimeInterval(3600) }
        let nextDay = { [start] in start.addingTimeInterval(86_400 * 2) }
        let today = WorkoutSummaryView.ViewModel(summary: makeSummary(), store: makeStore(), now: sameDay)
        let older = WorkoutSummaryView.ViewModel(summary: makeSummary(), store: makeStore(), now: nextDay)

        #expect(!today.canLogLift)

        today.save()
        older.save()
        #expect(today.canLogLift)
        #expect(!older.canLogLift)
    }

    @Test("log a lift opens the first muscle picked in the summary")
    func picksMuscleGroupToLog() {
        let viewModel = WorkoutSummaryView.ViewModel(summary: makeSummary(), store: makeStore())
        #expect(viewModel.muscleGroupToLog == nil)

        viewModel.toggle(.leg)
        viewModel.toggle(.chest)
        viewModel.save()
        #expect(viewModel.muscleGroupToLog == .chest)
    }

    @Test("the saved summary hides an empty description")
    func hidesEmptyDescription() {
        var summary = makeSummary()
        summary.rating = 3
        let viewModel = WorkoutSummaryView.ViewModel(summary: summary, store: makeStore())

        #expect(!viewModel.showsDescription)

        viewModel.edit()
        #expect(viewModel.showsDescription)
    }

    @Test("canceling an edit puts the saved details back")
    func cancelsEdit() {
        var summary = makeSummary()
        summary.description = "Push day"
        let viewModel = WorkoutSummaryView.ViewModel(summary: summary, store: makeStore())

        viewModel.edit()
        viewModel.description = "Pull day"
        viewModel.cancelEdit()

        #expect(viewModel.mode == .view)
        #expect(viewModel.description == "Push day")
    }

    @Test("formats the duration, date & rating like the designs")
    func formatsText() {
        let viewModel = WorkoutSummaryView.ViewModel(summary: makeSummary(), store: makeStore())
        let long = WorkoutSummaryView.ViewModel(summary: makeSummary(duration: 3723), store: makeStore())

        #expect(viewModel.durationText == "45 min 15 sec")
        #expect(long.durationText == "1 hr 2 min 3 sec")
        #expect(viewModel.dateText == "29 Mar 2024, 6:00pm - 6:45pm")
        #expect(viewModel.ratingText == nil)

        viewModel.rating = 3
        #expect(viewModel.ratingText == "3 · Good")
    }

    // MARK: - History

    @Test("history opens the saved summary, or an automatic one when there isn't one")
    func historyFindsSummaries() throws {
        let store = makeStore()
        store.save(makeSummary())
        let viewModel = WorkoutHistoryView.ViewModel(summaryStore: store)
        viewModel.loadSummaries()
        let saved = makeWorkout(id: "1")
        let unsaved = makeWorkout(id: "2")

        #expect(viewModel.summary(for: saved) == store.summary(for: "1"))
        #expect(try #require(viewModel.summary(for: unsaved)).isAutoLogged)
    }

    // MARK: - Store

    @Test("the store replaces a summary by id")
    func storeReplacesById() {
        let store = makeStore()
        var summary = makeSummary()

        store.save(summary)
        summary.description = "Updated"
        store.save(summary)

        #expect(store.summaries() == [summary])
    }

    @Test("each account only sees its own summaries, & gets them back after signing in again")
    func storeKeepsSummariesPerAccount() {
        let defaults = makeDefaults()
        var account: String? = "abc123"
        let store = WorkoutSummaryStore(defaults: defaults) { account }
        store.save(makeSummary())

        account = "xyz789"
        #expect(store.summaries().isEmpty)

        account = "abc123"
        #expect(store.summaries().count == 1)
    }

    @Test("unreadable saved data is set aside & new summaries still save")
    func storeRecoversFromUnreadableData() {
        let defaults = makeDefaults()
        let unreadable = Data("not json".utf8)
        defaults.set(unreadable, forKey: "\(Constants.UserDefaultsKeys.workoutSummaries).abc123")
        let store = WorkoutSummaryStore(defaults: defaults) { "abc123" }

        store.save(makeSummary())

        #expect(store.summaries().count == 1)
        #expect(defaults.data(forKey: "\(Constants.UserDefaultsKeys.unreadableWorkoutSummaries).abc123") == unreadable)
    }

    @Test("saving another summary for the same workout replaces the old one")
    func storeKeepsOneSummaryPerWorkout() throws {
        let store = makeStore()
        let workout = Workout(
            id: "1",
            userId: 1,
            workoutTime: "2024-03-29T18:00:00-04:00",
            facilityId: 1,
            gymName: "Teagle"
        )

        store.save(try #require(WorkoutSummary(workout: workout)))
        store.save(makeSummary())

        #expect(store.summaries().count == 1)
        #expect(store.summary(for: "1")?.isAutoLogged == false)
    }

}
