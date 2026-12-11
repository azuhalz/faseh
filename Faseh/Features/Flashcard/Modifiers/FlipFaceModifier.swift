//
//  FlipFaceModifier.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 11/12/26.
//

import SwiftUI

struct FlipFaceModifier: AnimatableModifier {

    var angle: Double
    let isFront: Bool

    var animatableData: Double {
        get { angle }
        set { angle = newValue }
    }

    func body(content: Content) -> some View {
        let isVisible = isFront
            ? angle <= 90
            : angle > 90

        let rotation = isFront
            ? angle
            : angle - 180

        content
            .opacity(isVisible ? 1 : 0)
            .rotation3DEffect(
                .degrees(rotation),
                axis: (x: 0, y: 1, z: 0),
                perspective: 0.5
            )
    }
}
