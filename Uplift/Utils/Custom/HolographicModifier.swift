//
//  HolographicModifier.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/21/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

struct HolographicModifier: ViewModifier {

    // MARK: - Properties

    let tilt: CGSize
    let showsSheen: Bool

    // MARK: - UI

    func body(content: Content) -> some View {
        content
            .overlay {
                if showsSheen {
                    LinearGradient(
                        colors: Constants.Holographic.sheenColors,
                        startPoint: UnitPoint(
                            x: tilt.width - Constants.Holographic.sheenStartOffset,
                            y: tilt.height - Constants.Holographic.sheenStartOffset
                        ),
                        endPoint: UnitPoint(
                            x: tilt.width + Constants.Holographic.sheenEndOffset,
                            y: tilt.height + Constants.Holographic.sheenEndOffset
                        )
                    )
                    .mask(content)
                    .opacity(Constants.Holographic.sheenOpacity)
                    .blendMode(.overlay)
                    .allowsHitTesting(false)
                }
            }
    }

}

extension View {

    func holographic(tilt: CGSize, showsSheen: Bool) -> some View {
        holographicSheen(tilt: tilt, isShown: showsSheen)
            .holographicTilt(tilt)
    }

    // goes before anything that turns the view, like a card flip, so the sheen turns with it
    func holographicSheen(tilt: CGSize, isShown: Bool) -> some View {
        modifier(HolographicModifier(tilt: tilt, showsSheen: isShown))
    }

    func holographicTilt(_ tilt: CGSize) -> some View {
        rotation3DEffect(
            .degrees(tilt.width * Constants.Holographic.maxRotation),
            axis: (x: 0, y: 1, z: 0)
        )
        .rotation3DEffect(
            .degrees(-tilt.height * Constants.Holographic.maxRotation),
            axis: (x: 1, y: 0, z: 0)
        )
    }

}
