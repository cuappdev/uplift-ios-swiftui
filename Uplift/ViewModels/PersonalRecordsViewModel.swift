//
//  PersonalRecordsViewModel.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/26/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation
import OSLog
import SwiftUI

extension PersonalRecordsView {

    @MainActor
    class ViewModel: ObservableObject {

        // MARK: - Properties

        @Published private(set) var records: [PersonalRecord] = []
        @Published private(set) var celebratedRecord: PersonalRecord?

        private let account: () -> String?
        private let defaults: UserDefaults
        private let now: () -> Date

        // saved per account so another account on the same phone never sees them
        private var recordsKey: String {
            "\(Constants.UserDefaultsKeys.personalRecords).\(account() ?? "")"
        }

        private var unreadableKey: String {
            "\(Constants.UserDefaultsKeys.unreadablePersonalRecords).\(account() ?? "")"
        }

        init(
            defaults: UserDefaults = .standard,
            account: @escaping @autoclosure () -> String? = UserSessionManager.shared.netID,
            now: @escaping () -> Date = Date.init
        ) {
            self.account = account
            self.defaults = defaults
            self.now = now
            load()
        }

        // MARK: - Functions

        @discardableResult
        func log(lift: String, weight: Double, reps: Int, muscleGroup: WorkoutMuscleGroup? = nil) -> Bool {
            let name = collapsingSpaces(in: lift)
            guard !Lift.key(for: name).isEmpty, isValid(weight), reps > 0 else { return false }

            let date = now()
            let entry = PersonalRecord.Entry(date: date, reps: reps, weight: weight)
            // only new names are cut to 40 characters, so lifts saved with longer names still match
            var record = record(named: name)
                ?? record(named: displayName(for: name))
                ?? newRecord(named: displayName(for: name), muscleGroup: muscleGroup)
            // one set per lift per day, so logging again fixes today's set
            let isSameDay: (PersonalRecord.Entry) -> Bool = { Calendar.current.isDate($0.date, inSameDayAs: date) }
            let replacesFirstSet = !record.entries.isEmpty && record.entries.allSatisfy(isSameDay)
            record.entries.removeAll(where: isSameDay)
            // fixing the first set you ever logged already got its celebration
            let isNewRecord = !record.beats(entry) && !replacesFirstSet

            record.entries.append(entry)
            records.removeAll { $0.id == record.id }
            records.insert(record, at: 0)
            save()

            if isNewRecord {
                celebratedRecord = record
            }
            return isNewRecord
        }

        // a guest can sign in without leaving the main view, so the account can change under it
        func reload() {
            records = []
            celebratedRecord = nil
            load()
        }

        func delete(_ record: PersonalRecord) {
            records.removeAll { $0.id == record.id }
            save()
        }

        func dismissCelebration() {
            celebratedRecord = nil
        }

        func stackedRecords(from topIndex: Int) -> [PersonalRecord] {
            guard !records.isEmpty else { return [] }

            let start = topIndex % records.count
            return Array((records[start...] + records[..<start]).prefix(Constants.PersonalRecords.visibleCards))
        }

        func isSwipe(_ translation: CGSize) -> Bool {
            abs(translation.width) > abs(translation.height)
        }

        func showsNextCard(after translation: CGSize) -> Bool {
            isSwipe(translation)
                && abs(translation.width) > Constants.PersonalRecords.swipeThreshold
                && records.count > 1
        }

        func cardOffset(for translation: CGSize) -> CGSize {
            CGSize(width: translation.width, height: translation.height / Constants.PersonalRecords.dragVerticalDamping)
        }

        func cardTilt(for offset: CGSize) -> CGSize {
            CGSize(
                width: offset.width / Constants.Holographic.dragDistance,
                height: offset.height / Constants.Holographic.dragDistance
            )
        }

        func record(named name: String) -> PersonalRecord? {
            let key = Lift.key(for: name)
            return records.first { Lift.key(for: $0.lift) == key }
        }

        func displayName(for lift: String) -> String {
            String(collapsingSpaces(in: lift).prefix(Constants.PersonalRecords.maxNameLength))
                .trimmingCharacters(in: .whitespaces)
        }

        func isToday(_ entry: PersonalRecord.Entry) -> Bool {
            Calendar.current.isDate(entry.date, inSameDayAs: now())
        }

        func icon(for muscleGroup: WorkoutMuscleGroup?) -> Image {
            muscleGroup?.image ?? Constants.Images.dumbbellOutline
        }

        func number(from text: String) -> Double? {
            // the decimal pad types the region's separator, e.g. "135,5"
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            return formatter.number(from: text)?.doubleValue ?? Double(text)
        }

        func weight(from text: String) -> Double? {
            number(from: text).flatMap { isValid($0) ? $0 : nil }
        }

        var levelUpText: String {
            let weights = [
                Constants.PersonalRecords.onePlate,
                Constants.PersonalRecords.twoPlates,
                Constants.PersonalRecords.threePlates
            ].map { Int($0) }
            return "Your card levels up at \(weights[0]), \(weights[1]) & \(weights[2]) lb."
        }

        func dateText(of entry: PersonalRecord.Entry) -> String {
            entry.date.formatted(date: .abbreviated, time: .omitted)
        }

        func bestText(of record: PersonalRecord) -> String {
            guard let best = record.best else { return "No sets yet" }
            return setText(of: best, lift: record.lift)
        }

        func subtitle(of record: PersonalRecord) -> String {
            guard let muscleGroup = record.muscleGroup else { return bestText(of: record) }
            return "\(muscleGroup.title) · \(bestText(of: record))"
        }

        func setText(of entry: PersonalRecord.Entry, lift: String) -> String {
            "\(weightText(entry.weight, lift: lift)) / \(entry.reps) rep\(entry.reps == 1 ? "" : "s")"
        }

        func weightText(_ weight: Double, lift: String) -> String {
            "\(weight.formatted()) \(unit(for: lift))"
        }

        func unit(for lift: String) -> String {
            Lift.named(lift)?.isPerHand == true ? "lb each" : "lb"
        }

        func deleteTitle(for record: PersonalRecord) -> String {
            "Delete \(record.lift)?"
        }

        func deleteMessage(for record: PersonalRecord) -> String {
            record.entries.count == 1
                ? "This deletes the set you logged."
                : "This deletes all \(record.entries.count) sets you logged."
        }

        func progressText(of record: PersonalRecord) -> String {
            guard let first = record.history.first, let best = record.best, record.entries.count > 1 else {
                return "Log more sets to see your progress"
            }

            let gain = best.weight - first.weight
            let since = first.date.formatted(.dateTime.month(.abbreviated).day())
            return gain > 0 ? "+\(gain.formatted()) lb since \(since)" : "Holding strong since \(since)"
        }

        private func newRecord(named name: String, muscleGroup: WorkoutMuscleGroup?) -> PersonalRecord {
            guard let lift = Lift.named(name) else {
                return PersonalRecord(lift: name, muscleGroup: muscleGroup)
            }
            return PersonalRecord(lift: lift.name, muscleGroup: lift.muscleGroup)
        }

        private func collapsingSpaces(in lift: String) -> String {
            lift.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        }

        private func isValid(_ weight: Double) -> Bool {
            weight.isFinite && weight > 0 && weight <= Constants.PersonalRecords.maxWeight
        }

        private func load() {
            guard let data = defaults.data(forKey: recordsKey) else { return }

            do {
                // lifts saved before the catalog don't have a muscle group yet
                records = try JSONDecoder().decode([PersonalRecord].self, from: data).map { record in
                    var record = record
                    record.muscleGroup = record.muscleGroup ?? Lift.named(record.lift)?.muscleGroup
                    return record
                }
            } catch {
                Logger.data.error("Error in PersonalRecordsViewModel.load: \(error)")
                // set the unreadable data aside so the next save doesn't overwrite it
                defaults.set(data, forKey: unreadableKey)
                defaults.removeObject(forKey: recordsKey)
            }
        }

        private func save() {
            do {
                defaults.set(try JSONEncoder().encode(records), forKey: recordsKey)
            } catch {
                Logger.data.error("Error in PersonalRecordsViewModel.save: \(error)")
            }
        }

    }

}
