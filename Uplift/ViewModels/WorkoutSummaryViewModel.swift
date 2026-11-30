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
        @Published var rating: Int
        @Published var title: String

        var isEditing: Bool {
            mode != .view
        }

        var sliderRating: Double {
            get { Double(rating) }
            set { rating = Int(newValue) }
        }

        init(summary: WorkoutSummary, mode: Mode) {
            self.mode = mode
            self.summary = summary
            self.description = summary.description
            self.muscleGroups = summary.muscleGroups
            self.rating = summary.rating
            self.title = summary.title
        }

        // MARK: - Functions

        func edit() {
            mode = .edit
        }

        func save() {
            summary.description = description
            summary.muscleGroups = muscleGroups
            summary.rating = rating
            summary.title = title
            mode = .view
        }

    }

}
