//
//  WorkoutSummaryViewModel.swift
//  Uplift
//
//  Created by Kaylee Ulep on 11/18/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation

extension WorkoutSummaryView {

    @MainActor
    class ViewModel: ObservableObject {

        enum Mode {
            case create
            case edit
            case view
        }

        // MARK: - Properties

        @Published private(set) var mode: Mode
        @Published private(set) var summary: WorkoutSummary
        @Published var description: String
        @Published var muscleGroups: [WorkoutMuscleGroup]
        @Published var rating: Int?

        let ratingLabels = ["Off day", "Low", "Decent", "Good", "Great", "Excellent"]

        private static let dateFormatter = makeFormatter("d MMM yyyy, h:mma")
        private static let timeFormatter = makeFormatter("h:mma")

        private let now: () -> Date
        private let store: WorkoutSummaryStoring

        init(
            summary: WorkoutSummary,
            mode: Mode? = nil,
            store: WorkoutSummaryStoring = WorkoutSummaryStore(),
            now: @escaping () -> Date = Date.init
        ) {
            self.mode = mode ?? (summary.isAutoLogged || summary.hasDetails ? .view : .create)
            self.now = now
            self.store = store
            self.summary = summary
            self.description = summary.description
            self.muscleGroups = summary.muscleGroups
            self.rating = summary.rating
        }

        // MARK: - Functions

        func edit() {
            mode = .edit
        }

        func toggle(_ muscleGroup: WorkoutMuscleGroup) {
            if muscleGroups.contains(muscleGroup) {
                muscleGroups.removeAll { $0 == muscleGroup }
            } else {
                muscleGroups = WorkoutMuscleGroup.allCases.filter { muscleGroups.contains($0) || $0 == muscleGroup }
            }
        }

        func cancelEdit() {
            description = summary.description
            muscleGroups = summary.muscleGroups
            rating = summary.rating
            mode = .view
        }

        func reloadSavedSummary() {
            guard let saved = store.summary(matching: summary), saved != summary else { return }

            summary = saved
            description = saved.description
            muscleGroups = saved.muscleGroups
            rating = saved.rating
            if saved.hasDetails {
                mode = .view
            }
        }

        func save() {
            summary.description = description
            summary.muscleGroups = muscleGroups
            rating = rating ?? 0
            summary.rating = rating
            store.save(summary)
            mode = .view
        }

        // MARK: - Computed Properties

        var isEditing: Bool {
            mode != .view
        }

        // lifts always log to today, so only offer it for today's workout
        var canLogLift: Bool {
            mode == .view && Calendar.current.isDate(summary.endDate ?? summary.startDate, inSameDayAs: now())
        }

        // same order as the muscle sections in log a lift
        var muscleGroupToLog: WorkoutMuscleGroup? {
            summary.muscleGroups.min { $0.title < $1.title }
        }

        var showsNoDetails: Bool {
            !isEditing && !summary.hasDetails
        }

        var showsAutoLoggedBanner: Bool {
            showsNoDetails && summary.isAutoLogged
        }

        var showsDescription: Bool {
            isEditing || !summary.description.isEmpty
        }

        var showsEditIcon: Bool {
            !isEditing && summary.hasDetails
        }

        var sliderRating: Double {
            get { Double(rating ?? 0) }
            set { rating = Int(newValue.rounded()) }
        }

        var sliderRange: ClosedRange<Double> {
            0...Double(ratingLabels.count - 1)
        }

        var stars: ClosedRange<Int> {
            1...(ratingLabels.count - 1)
        }

        var ratingText: String? {
            rating.map { "\($0) · \(ratingLabels[$0])" }
        }

        var headerTitle: String {
            isEditing ? Constants.WorkoutSummary.saveTitle : summary.title
        }

        var locationText: String {
            summary.gymName ?? "Unknown location"
        }

        var durationText: String? {
            guard let endDate = summary.endDate else { return nil }
            let total = max(0, Int(endDate.timeIntervalSince(summary.startDate)))
            let hours = total / 3600
            let minutes = total % 3600 / 60
            let seconds = total % 60
            return hours > 0 ? "\(hours) hr \(minutes) min \(seconds) sec" : "\(minutes) min \(seconds) sec"
        }

        var dateText: String {
            let start = Self.dateFormatter.string(from: summary.startDate)
            guard let endDate = summary.endDate else { return start }
            return "\(start) - \(Self.timeFormatter.string(from: endDate))"
        }

        // MARK: - Helpers

        func isStarFilled(_ star: Int) -> Bool {
            star <= (rating ?? 0)
        }

        private static func makeFormatter(_ format: String) -> DateFormatter {
            let formatter = DateFormatter()
            formatter.locale = Locale(identifier: "en_US_POSIX")
            formatter.dateFormat = format
            formatter.amSymbol = "am"
            formatter.pmSymbol = "pm"
            return formatter
        }

    }

}
