//
//  MinimizedWorkoutBar.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 10/30/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

struct MinimizedWorkoutBar: View {

    // MARK: - Properties

    @ObservedObject var viewModel: WorkoutInProgressView.ViewModel

    let namespace: Namespace.ID

    // MARK: - UI

    var body: some View {
        Button {
            viewModel.expandBar()
        } label: {
            ZStack {
                HStack {
                    chevron
                        .fadeInOnAppear()

                    Spacer()
                }

                details
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 18)
            .background(card)
        }
        .buttonStyle(.plain)
    }

    private var card: some View {
        Constants.WorkoutInProgress.cardShape
            .fill(Constants.Colors.white)
            .overlay {
                Constants.WorkoutInProgress.cardShape
                    .strokeBorder(Constants.Colors.gray01, lineWidth: 1)
                    .mask {
                        Rectangle()
                            .padding(.bottom, 1)
                    }
            }
            .matchedGeometryEffect(id: Constants.WorkoutInProgress.cardId, in: namespace)
            .upliftShadow(Constants.Shadows.mediumDark)
    }

    private var chevron: some View {
        Constants.Images.chevronDown
            .renderingMode(.template)
            .resizable()
            .scaledToFit()
            .frame(width: 16, height: 16)
            .rotationEffect(.degrees(180))
            .foregroundStyle(Constants.Colors.black)
    }

    private var details: some View {
        VStack(spacing: 4) {
            Text(viewModel.barTitle)
                .font(Constants.Fonts.h2)
                .foregroundStyle(Constants.Colors.black)
                .matchedGeometryEffect(id: Constants.WorkoutInProgress.titleId, in: namespace)

            subtitle
                .font(Constants.Fonts.bodyNormal)
                .foregroundStyle(Constants.Colors.gray04)
                .fadeInOnAppear()
        }
    }

    @ViewBuilder
    private var subtitle: some View {
        if let workout = viewModel.activeWorkout {
            TimelineView(.periodic(from: workout.startDate, by: 1)) { context in
                Text("Duration: \(viewModel.durationText(at: context.date))")
                    .onChange(of: context.date) { date in
                        viewModel.finishIfExpired(at: date)
                    }
                    .onAppear {
                        viewModel.finishIfExpired(at: context.date)
                    }
            }
        } else if let summary = viewModel.finishedSummary {
            Text(summary.title)
        }
    }

}

@available(iOS 17.0, *)
#Preview {
    @Previewable @Namespace var namespace
    let viewModel = WorkoutInProgressView.ViewModel(defaults: UserDefaults(suiteName: "preview") ?? .standard)
    viewModel.start(gym: nil, workoutId: nil)
    return MinimizedWorkoutBar(viewModel: viewModel, namespace: namespace)
}
