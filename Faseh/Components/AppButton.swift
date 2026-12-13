//
//  AppButton.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 08/12/26.
//

import SwiftUI

enum AppButtonStyle {
    case primary
    case secondary
    case outline
}

struct AppButton<Label: View>: View {
    let style: AppButtonStyle
    let horizontalPadding: CGFloat
    let verticalPadding: CGFloat
    let action: () -> Void
    let label: Label

    init(
        style: AppButtonStyle = .primary,
        horizontalPadding: CGFloat = 0,
        verticalPadding: CGFloat = 0,
        action: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) {
        self.style = style
        self.horizontalPadding = horizontalPadding
        self.verticalPadding = verticalPadding
        self.action = action
        self.label = label()
    }

    var body: some View {
        Button(action: action) {
            label
                .font(AppTypography.button)
                .frame(maxWidth: .infinity)
                .frame(minHeight: 58)
                .padding(.vertical, verticalPadding)
                .background(backgroundColor)
                .foregroundStyle(foregroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay {
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(borderColor, lineWidth: borderWidth)
                }
        }
        .buttonStyle(.plain)
        .padding(.horizontal, horizontalPadding)
    }

    private var backgroundColor: Color {
        switch style {
        case .primary:
            Color("PrimaryBlue")
        case .secondary, .outline:
            Color("AppBackground")
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .primary:
            .white
        case .secondary:
            Color("DarkNavy")
        case .outline:
            Color("PrimaryBlue")
        }
    }

    private var borderColor: Color {
        switch style {
        case .primary:
            .clear
        case .secondary:
            Color("LightBlue")
        case .outline:
            Color("PrimaryBlue")
        }
    }

    private var borderWidth: CGFloat {
        style == .primary ? 0 : 1.5
    }
}
