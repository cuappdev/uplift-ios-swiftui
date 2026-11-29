//
//  PersonalRecordsViewModel.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/26/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Foundation
import OSLog

extension PersonalRecordsView {

    @MainActor
    class ViewModel: ObservableObject {

        // MARK: - Properties

        @Published private(set) var records: [PersonalRecord] = []
        @Published private(set) var celebratedRecord: PersonalRecord?

        private let account: String
        private let defaults: UserDefaults
        private let now: () -> Date

        // saved per account so another account on the same phone never sees them
        private var recordsKey: String {
            "\(Constants.UserDefaultsKeys.personalRecords).\(account)"
        }

        private var unreadableKey: String {
            "\(Constants.UserDefaultsKeys.unreadablePersonalRecords).\(account)"
        }

        init(
            defaults: UserDefaults = .standard,
            account: String? = UserSessionManager.shared.netID,
            now: @escaping () -> Date = Date.init
        ) {
            self.account = account ?? ""
            self.defaults = defaults
            self.now = now
            load()
        }

        // MARK: - Functions

        @discardableResult
        func log(lift: String, weight: Double, reps: Int) -> Bool {
            let name = lift.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !name.isEmpty, isValid(weight), reps > 0 else { return false }

            let entry = PersonalRecord.Entry(date: now(), reps: reps, weight: weight)
            var record = records.first { $0.lift.caseInsensitiveCompare(name) == .orderedSame }
                ?? PersonalRecord(lift: name)
            let isNewRecord = !record.beats(entry)

            record.entries.append(entry)
            records.removeAll { $0.id == record.id }
            records.insert(record, at: 0)
            save()

            if isNewRecord {
                celebratedRecord = record
            }
            return isNewRecord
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

        func weight(from text: String) -> Double? {
            // the decimal pad types the region's separator, e.g. "135,5"
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            let weight = formatter.number(from: text)?.doubleValue ?? Double(text)
            return weight.flatMap { isValid($0) ? $0 : nil }
        }

        func canLog(lift: String, weightText: String) -> Bool {
            !lift.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && weight(from: weightText) != nil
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
            return "\(best.weight.formatted()) lb / \(best.reps) rep\(best.reps == 1 ? "" : "s")"
        }

        func progressText(of record: PersonalRecord) -> String {
            guard let first = record.history.first, let best = record.best, record.entries.count > 1 else {
                return "Log more sets to see your progress"
            }

            let gain = best.weight - first.weight
            let since = first.date.formatted(.dateTime.month(.abbreviated).day())
            return gain > 0 ? "+\(gain.formatted()) lb since \(since)" : "Holding strong since \(since)"
        }

        private func isValid(_ weight: Double) -> Bool {
            weight.isFinite && weight > 0 && weight <= Constants.PersonalRecords.maxWeight
        }

        private func load() {
            guard let data = defaults.data(forKey: recordsKey) else { return }

            do {
                records = try JSONDecoder().decode([PersonalRecord].self, from: data)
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
