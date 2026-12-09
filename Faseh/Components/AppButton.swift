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
}

struct AppButton<Label: View>: View {
    let style: AppButtonStyle
    let action: () -> Void
    let label: Label

    init(
        style: AppButtonStyle = .primary,
        action: @escaping () -> Void,
        @ViewBuilder label: () -> Label
    ) {
        self.style = style
        self.action = action
        self.label = label()
    }

    var body: some View {
        Button(action: action) {
            label
                .font(AppTypography.button)
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(backgroundColor)
                .foregroundStyle(foregroundColor)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay {
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(borderColor, lineWidth: borderWidth)
                }
        }
        .buttonStyle(.plain)
    }

    private var backgroundColor: Color {
        switch style {
        case .primary:
            Color("PrimaryBlue")
        case .secondary:
            Color("AppBackground")
        }
    }

    private var foregroundColor: Color {
        switch style {
        case .primary:
            .white
        case .secondary:
            Color("DarkNavy")
        }
    }

    private var borderColor: Color {
        switch style {
        case .primary:
            .clear
        case .secondary:
            Color("LightBlue")
        }
    }

    private var borderWidth: CGFloat {
        style == .secondary ? 1.5 : 0
    }
}


#Preview("App Button") {
    VStack(spacing: 16) {
        AppButton(style: .primary, action: {}) {
            Text("Primary Button")
        }

        AppButton(style: .secondary, action: {}) {
            Label("Secondary Button", systemImage: "envelope")
        }
    }
    .padding(24)
    .background(Color("AppBackground"))
}

