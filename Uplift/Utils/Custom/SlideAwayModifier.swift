//
//  SlideAwayModifier.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/29/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

struct SlideAwayModifier: ViewModifier {

    let isSlidingAway: Bool

    func body(content: Content) -> some View {
        content
            .offset(y: isSlidingAway ? UIScreen.main.bounds.height : 0)
            .allowsHitTesting(!isSlidingAway)
    }

}

extension View {

    func slidesAway(_ isSlidingAway: Bool) -> some View {
        modifier(SlideAwayModifier(isSlidingAway: isSlidingAway))
    }

}

extension Binding where Value == Bool {

    @MainActor
    func slideAway(then end: @escaping () -> Void) {
        Task {
            let duration = Constants.WorkoutInProgress.slideAwayDuration
            withAnimation(.easeIn(duration: duration)) {
                wrappedValue = true
            }

            try? await Task.sleep(for: .seconds(duration))
            var transaction = Transaction()
            transaction.disablesAnimations = true
            withTransaction(transaction, end)
        }
    }

}
