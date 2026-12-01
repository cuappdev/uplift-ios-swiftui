//
//  PersonalRecordStack.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/29/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

struct PersonalRecordStack: View {

    // MARK: - Properties

    @ObservedObject var viewModel: PersonalRecordsView.ViewModel
    let onUpdate: (PersonalRecord) -> Void

    @State private var dragOffset: CGSize = .zero
    @State private var topIndex = 0

    // MARK: - UI

    var body: some View {
        ZStack {
            let visible = Array(viewModel.stackedRecords(from: topIndex).enumerated())
            ForEach(visible, id: \.element.id) { index, record in
                card(record, depth: index)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .frame(height: Constants.PersonalRecords.cardSize.height)
        .onChange(of: viewModel.records) { _ in
            topIndex = 0
        }
    }

    private func card(_ record: PersonalRecord, depth: Int) -> some View {
        let isTop = depth == 0
        return PersonalRecordCard(
            record: record,
            icon: viewModel.icon(for: record.muscleGroup),
            bestText: viewModel.bestText(of: record),
            progressText: viewModel.progressText(of: record),
            tilt: isTop ? viewModel.cardTilt(for: dragOffset) : .zero
        ) {
            onUpdate(record)
        }
        .scaleEffect(1 - CGFloat(depth) * Constants.PersonalRecords.depthScale, anchor: .trailing)
        .offset(x: CGFloat(depth) * Constants.PersonalRecords.depthOffset)
        .offset(isTop ? dragOffset : .zero)
        .rotationEffect(.degrees(isTop ? dragOffset.width / Constants.PersonalRecords.dragRotationDivisor : 0))
        .zIndex(Double(-depth))
        .simultaneousGesture(isTop ? swipeGesture : nil)
    }

    private var swipeGesture: some Gesture {
        DragGesture(minimumDistance: Constants.PersonalRecords.dragMinimumDistance)
            .onChanged { value in
                guard viewModel.isSwipe(value.translation) else { return }
                dragOffset = viewModel.cardOffset(for: value.translation)
            }
            .onEnded { value in
                withAnimation(Constants.PersonalRecords.swipeAnimation) {
                    if viewModel.showsNextCard(after: value.translation) {
                        topIndex += 1
                        Haptics.shared.play(.light)
                    }
                    dragOffset = .zero
                }
            }
    }

}
