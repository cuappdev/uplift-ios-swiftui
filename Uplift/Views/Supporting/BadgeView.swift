//
//  BadgeView.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/15/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

struct BadgeView: View {

    // MARK: - Properties

    let badge: Badge
    let isEarned: Bool
    var progress: Double = 0
    var size: CGFloat = Constants.Badges.artSize
    var showsTitle = true

    // MARK: - UI

    var body: some View {
        VStack(spacing: Constants.Badges.titleSpacing) {
            art
                .frame(width: size, height: size)

            progressBar

            if showsTitle {
                Text(badge.title)
                    .font(Constants.Badges.titleFont)
                    .foregroundStyle(Constants.Colors.black)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(badge.title)
        .accessibilityValue(isEarned ? "Earned" : "Locked")
    }

    private var art: some View {
        Group {
            switch badge.art {
            case .flame(let level):
                shape("badge_flame_\(level)", numberOffset: Constants.Badges.flameNumberOffset)
            case .gem(let level):
                shape("badge_gem_\(level)", numberOffset: Constants.Badges.gemNumberOffset)
            case .wreath(let level):
                shape("badge_wreath_\(level)", numberOffset: 0)
            }
        }
        .grayscale(isEarned ? 0 : 1)
    }

    private func shape(_ imageName: String, numberOffset: CGFloat) -> some View {
        Image(imageName)
            .resizable()
            .scaledToFit()
            .overlay {
                if let number = badge.number {
                    Text("\(number)")
                        .font(Constants.Badges.numberFont(for: size))
                        .foregroundStyle(Constants.Colors.black)
                        .offset(y: size * numberOffset)
                }
            }
    }

    @ViewBuilder
    private var progressBar: some View {
        if !isEarned && progress > 0 {
            Capsule()
                .fill(Constants.Colors.gray01)
                .overlay(alignment: .leading) {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(Constants.Colors.yellow)
                            .frame(width: proxy.size.width * progress)
                    }
                }
                .frame(width: size * Constants.Badges.progressBarScale, height: Constants.Badges.progressBarHeight)
        }
    }

}
