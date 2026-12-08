//
//  AuthBottomWave.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 08/12/26.
//

import SwiftUI

struct AuthBottomWave: View {
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                WaveShape(
                    firstWaveHeight: 0.75,
                    secondWaveHeight: 0.45
                )
                .fill(Color("LightBlue"))

                WaveShape(
                    firstWaveHeight: 0.95,
                    secondWaveHeight: 0.70
                )
                .fill(Color("LightBlue").opacity(0.65))
            }
            .frame(
                width: geometry.size.width,
                height: geometry.size.height
            )
        }
        .frame(height: 85)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct WaveShape: Shape {
    let firstWaveHeight: CGFloat
    let secondWaveHeight: CGFloat

    func path(in rect: CGRect) -> Path {
        var path = Path()

        path.move(to: CGPoint(x: 0, y: rect.height * firstWaveHeight))

        path.addCurve(
            to: CGPoint(x: rect.width, y: rect.height * secondWaveHeight),
            control1: CGPoint(
                x: rect.width * 0.30,
                y: rect.height * 0.10
            ),
            control2: CGPoint(
                x: rect.width * 0.65,
                y: rect.height * 1.20
            )
        )

        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()

        return path
    }
}

#Preview {
    AuthBottomWave()
}

