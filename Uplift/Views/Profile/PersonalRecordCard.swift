//
//  PersonalRecordCard.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/28/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import Charts
import SwiftUI

struct PersonalRecordCard: View {

    // MARK: - Properties

    let record: PersonalRecord
    let bestText: String
    let progressText: String
    var tilt: CGSize = .zero
    var onUpdate: (() -> Void)?

    @State private var isFlipped = false

    private var isDark: Bool {
        record.tier == .starter
    }

    // MARK: - UI

    var body: some View {
        ZStack {
            front
                .opacity(isFlipped ? 0 : 1)

            back
                .opacity(isFlipped ? 1 : 0)
                .rotation3DEffect(.degrees(180), axis: (x: 0, y: 1, z: 0))
        }
        .padding(Constants.PersonalRecords.cardPadding)
        .frame(width: Constants.PersonalRecords.cardSize.width, height: Constants.PersonalRecords.cardSize.height)
        .background(background)
        .rotation3DEffect(.degrees(isFlipped ? 180 : 0), axis: (x: 0, y: 1, z: 0))
        .holographic(tilt: tilt, showsSheen: record.tier == .threePlates)
        .onTapGesture {
            withAnimation(Constants.PersonalRecords.flipAnimation) {
                isFlipped.toggle()
            }
        }
    }

    private var front: some View {
        VStack(spacing: Constants.PersonalRecords.cardSpacing) {
            seal

            Text(record.lift)
                .font(Constants.Fonts.h1)
                .foregroundStyle(isDark ? Constants.Colors.yellow : Constants.Colors.black)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(Constants.PersonalRecords.liftScale)

            Text(bestText)
                .font(Constants.Fonts.f2)
                .foregroundStyle(subtitleColor)

            if let onUpdate {
                updateButton(action: onUpdate)
            }
        }
    }

    private var back: some View {
        VStack(alignment: .leading, spacing: Constants.PersonalRecords.historySpacing) {
            Text(record.lift)
                .font(Constants.Fonts.h2)
                .foregroundStyle(textColor)

            Chart(record.history, id: \.date) { entry in
                LineMark(x: .value("Date", entry.date), y: .value("Weight", entry.weight))
                    .interpolationMethod(.catmullRom)
                PointMark(x: .value("Date", entry.date), y: .value("Weight", entry.weight))
            }
            .foregroundStyle(textColor)
            .chartYScale(domain: .automatic(includesZero: false))
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: Constants.PersonalRecords.axisMarkCount)) { _ in
                    AxisValueLabel(format: .dateTime.month(.abbreviated))
                        .foregroundStyle(textColor)
                }
            }
            .chartYAxis {
                AxisMarks(
                    position: .leading,
                    values: .automatic(desiredCount: Constants.PersonalRecords.axisMarkCount)
                ) { _ in
                    AxisGridLine()
                    AxisValueLabel()
                        .foregroundStyle(textColor)
                }
            }

            Text(progressText)
                .font(Constants.Fonts.labelBold)
                .foregroundStyle(textColor)
        }
    }

    private var textColor: Color {
        isDark ? Constants.Colors.yellow : Constants.Colors.black
    }

    private var seal: some View {
        Constants.Images.prSeal
            .resizable()
            .scaledToFit()
            .frame(width: Constants.PersonalRecords.sealSize, height: Constants.PersonalRecords.sealSize)
            .overlay {
                Image(systemName: "dumbbell.fill")
                    .font(Constants.Fonts.h1)
                    .rotationEffect(.degrees(Constants.PersonalRecords.sealIconRotation))
                    .foregroundStyle(Constants.Colors.yellow)
            }
    }

    private func updateButton(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text("Update")
                .font(Constants.Fonts.labelBold)
                .foregroundStyle(Constants.Colors.white)
                .padding(.horizontal, Constants.PersonalRecords.updateHorizontalPadding)
                .padding(.vertical, Constants.PersonalRecords.updateVerticalPadding)
                .background(Constants.Colors.black)
                .overlay(Capsule().stroke(Constants.Colors.yellow, lineWidth: Constants.PersonalRecords.borderWidth))
                .clipShape(Capsule())
        }
    }

    private var background: some View {
        let shape = RoundedRectangle(cornerRadius: Constants.PersonalRecords.cardCornerRadius)
        return shape
            .fill(LinearGradient(colors: fillColors, startPoint: .topLeading, endPoint: .bottomTrailing))
            .overlay(
                shape
                    .inset(by: Constants.PersonalRecords.borderInset)
                    .stroke(
                        LinearGradient(colors: borderColors, startPoint: .top, endPoint: .bottom),
                        lineWidth: Constants.PersonalRecords.borderWidth
                    )
            )
            .shadow(
                color: Constants.Colors.black.opacity(Constants.PersonalRecords.cardShadowOpacity),
                radius: Constants.PersonalRecords.cardShadowRadius,
                y: Constants.PersonalRecords.cardShadowY
            )
    }

    private var fillColors: [Color] {
        switch record.tier {
        case .starter:
            Constants.PersonalRecords.blackCard
        case .onePlate:
            Constants.PersonalRecords.orangeCard
        case .twoPlates, .threePlates:
            Constants.PersonalRecords.goldCard
        }
    }

    private var borderColors: [Color] {
        isDark
            ? [Constants.Colors.lightYellow, Constants.Colors.yellow]
            : [Constants.Colors.black, Constants.Colors.yellow]
    }

    private var subtitleColor: Color {
        isDark ? Constants.Colors.gray02 : Constants.Colors.black.opacity(Constants.PersonalRecords.subtitleOpacity)
    }

}
