//
//  ProfileFormActions.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 13/12/26.
//

import SwiftUI

struct ProfileFormActions: View {
    let onCancel: () -> Void
    let onSave: () -> Void

    var body: some View {
        HStack(spacing: AppSpacing.small) {
            actionButton(
                title: "Cancel",
                background: Color("AppBackground"),
                foreground: Color("PrimaryBlue"),
                border: Color("PrimaryBlue"),
                action: onCancel
            )

            actionButton(
                title: "Save",
                background: Color("PrimaryBlue"),
                foreground: .white,
                border: .clear,
                action: onSave
            )
        }
    }

    private func actionButton(
        title: String,
        background: Color,
        foreground: Color,
        border: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Text(title)
                .font(AppTypography.button)
                .foregroundStyle(foreground)
                .frame(maxWidth: .infinity)
                .frame(height: 58)
                .background(background)
                .clipShape(RoundedRectangle(cornerRadius: 18))
                .overlay {
                    RoundedRectangle(cornerRadius: 18)
                        .stroke(border, lineWidth: 1.5)
                }
        }
        .buttonStyle(.plain)
    }
}
