//
//  BadgeDetailView.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/20/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

struct BadgeDetailView: View {

    // MARK: - Properties

    let badge: Badge
    @ObservedObject var viewModel: AchievementsView.ViewModel
    var isNew = false
    let onClose: () -> Void

    @StateObject private var motion = MotionManager()
    @State private var confettiTrigger = 0
    @State private var dragTilt: CGSize = .zero
    @State private var isRevealed = false
    @State private var shareImage: Image?
    @State private var showsText = false

    private var tilt: CGSize {
        CGSize(
            width: max(-1, min(1, motion.tilt.width + dragTilt.width)),
            height: max(-1, min(1, motion.tilt.height + dragTilt.height))
        )
    }

    private var isEarned: Bool {
        viewModel.isEarned(badge)
    }

    // MARK: - UI

    var body: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(Constants.Colors.black.opacity(Constants.BadgeDetail.backdropOpacity))
                .ignoresSafeArea()

            VStack(spacing: Constants.BadgeDetail.spacing) {
                if isNew {
                    Text("NEW BADGE UNLOCKED")
                        .font(Constants.Fonts.labelBold)
                        .tracking(Constants.BadgeDetail.bannerTracking)
                        .foregroundStyle(Constants.Colors.yellow)
                        .opacity(showsText ? 1 : 0)
                }

                art
                    .gesture(tiltGesture)
                    .celebrationConfetti(trigger: $confettiTrigger)
                text
            }
            .padding(.horizontal, Constants.BadgeDetail.horizontalPadding)
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onClose)
        .onAppear(perform: reveal)
        .onDisappear(perform: motion.stop)
    }

    private var art: some View {
        ZStack {
            if isEarned {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Constants.Colors.yellow.opacity(Constants.BadgeDetail.glowOpacity), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: Constants.BadgeDetail.glowSize / 2
                        )
                    )
                    .frame(width: Constants.BadgeDetail.glowSize, height: Constants.BadgeDetail.glowSize)
                    .scaleEffect(isRevealed ? 1 : Constants.BadgeDetail.glowHiddenScale)
                    .opacity(isRevealed ? 1 : 0)
            }

            BadgeView(
                badge: badge,
                isEarned: isEarned,
                size: Constants.BadgeDetail.artSize,
                showsTitle: false
            )
            .holographic(tilt: isEarned ? tilt : .zero, showsSheen: isEarned && badge.isLegendary)
            .rotation3DEffect(.degrees(isRevealed ? 0 : Constants.BadgeDetail.spinDegrees), axis: (x: 0, y: 1, z: 0))
            .scaleEffect(isRevealed ? 1 : Constants.BadgeDetail.hiddenScale)
        }
    }

    private var tiltGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                dragTilt = CGSize(
                    width: value.translation.width / Constants.Holographic.dragDistance,
                    height: value.translation.height / Constants.Holographic.dragDistance
                )
            }
            .onEnded { _ in
                withAnimation(Constants.BadgeDetail.tiltResetAnimation) {
                    dragTilt = .zero
                }
            }
    }

    private var text: some View {
        VStack(spacing: Constants.BadgeDetail.textSpacing) {
            Text(badge.title)
                .font(Constants.Fonts.h1)
                .foregroundStyle(Constants.Colors.white)

            Text(viewModel.summary(of: badge))
                .font(Constants.Fonts.h3)
                .foregroundStyle(isEarned ? Constants.Colors.yellow : Constants.Colors.gray02)

            Text(badge.detail)
                .font(Constants.Fonts.bodyNormal)
                .foregroundStyle(Constants.Colors.gray02)
                .multilineTextAlignment(.center)

            if let shareImage {
                ShareLink(
                    item: shareImage,
                    preview: SharePreview(badge.title, image: shareImage)
                ) {
                    Label("Share", systemImage: "square.and.arrow.up")
                        .font(Constants.Fonts.h3)
                        .foregroundStyle(Constants.Colors.black)
                        .padding(.horizontal, Constants.BadgeDetail.shareHorizontalPadding)
                        .padding(.vertical, Constants.BadgeDetail.shareVerticalPadding)
                        .background(Constants.Colors.yellow)
                        .clipShape(Capsule())
                }
                .padding(.top, Constants.BadgeDetail.shareTopPadding)
            }
        }
        .opacity(showsText ? 1 : 0)
        .offset(y: showsText ? 0 : Constants.BadgeDetail.textOffset)
    }

    private func reveal() {
        if isEarned {
            motion.start()
            renderShareImage()
        }
        Haptics.shared.play(isEarned ? .heavy : .light)
        withAnimation(Constants.BadgeDetail.revealAnimation) {
            isRevealed = true
        }
        if isNew {
            confettiTrigger += 1
        }
        withAnimation(Constants.BadgeDetail.textAnimation) {
            showsText = true
        }
    }

    private func renderShareImage() {
        let renderer = ImageRenderer(content: BadgeShareCard(badge: badge, summary: viewModel.summary(of: badge)))
        renderer.scale = Constants.ShareCard.renderScale
        shareImage = renderer.uiImage.map(Image.init(uiImage:))
    }

}

extension View {

    func badgeDetail(
        _ badge: Binding<Badge?>,
        viewModel: AchievementsView.ViewModel,
        isNew: Bool = false
    ) -> some View {
        overlay {
            if let selected = badge.wrappedValue {
                BadgeDetailView(badge: selected, viewModel: viewModel, isNew: isNew) {
                    withAnimation(Constants.BadgeDetail.closeAnimation) {
                        badge.wrappedValue = nil
                    }
                }
                .transition(.opacity)
            }
        }
    }

}
