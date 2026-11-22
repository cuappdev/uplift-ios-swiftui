//
//  ConfettiView.swift
//  Uplift
//
//  Created by Anatoli Monsalve on 11/22/26.
//  Copyright © 2026 Cornell AppDev. All rights reserved.
//

import SwiftUI

struct ConfettiView: View {

    // MARK: - Types

    private struct Piece {
        let angle: Double
        let color: Color
        let size: CGFloat
        let speed: Double
        let spin: Double
    }

    // MARK: - Properties

    @State private var isFinished = false
    @State private var pieces = Self.makePieces()
    @State private var startDate = Date()

    // MARK: - UI

    var body: some View {
        if !isFinished {
            burst
        }
    }

    private var burst: some View {
        TimelineView(.animation) { timeline in
            Canvas { context, size in
                let elapsed = timeline.date.timeIntervalSince(startDate)
                guard elapsed < Constants.Confetti.duration else { return }

                let origin = CGPoint(x: size.width / 2, y: size.height / 2)
                let fade = 1 - elapsed / Constants.Confetti.duration

                for piece in pieces {
                    let position = CGPoint(
                        x: origin.x + cos(piece.angle) * piece.speed * elapsed,
                        y: origin.y + sin(piece.angle) * piece.speed * elapsed
                            + Constants.Confetti.gravity * elapsed * elapsed / 2
                    )

                    var pieceContext = context
                    pieceContext.opacity = fade
                    pieceContext.translateBy(x: position.x, y: position.y)
                    pieceContext.rotate(by: .radians(piece.spin * elapsed))
                    pieceContext.fill(
                        Path(CGRect(x: -piece.size / 2, y: -piece.size / 4, width: piece.size, height: piece.size / 2)),
                        with: .color(piece.color)
                    )
                }
            }
        }
        .allowsHitTesting(false)
        .onAppear {
            startDate = Date()
        }
        .task {
            try? await Task.sleep(for: .seconds(Constants.Confetti.duration))
            isFinished = true
        }
    }

    // MARK: - Helpers

    private static func makePieces() -> [Piece] {
        (0..<Constants.Confetti.count).map { _ in
            Piece(
                angle: .random(in: Constants.Confetti.angleRange),
                color: Constants.Confetti.colors.randomElement() ?? Constants.Colors.yellow,
                size: .random(in: Constants.Confetti.sizeRange),
                speed: .random(in: Constants.Confetti.speedRange),
                spin: .random(in: Constants.Confetti.spinRange)
            )
        }
    }

}
