//
//  AuthButtons.swift
//  Faseh
//

import SwiftUI

struct AuthGoogleButton: View {
    let action: () -> Void

    var body: some View {
        AppButton(style: .secondary, action: action) {
            HStack(spacing: AppSpacing.medium) {
                Text("G")
                    .font(.system(size: 25, weight: .bold))
                    .foregroundStyle(Color("PrimaryBlue"))

                Text("Continue with Google")
                    .foregroundStyle(Color("DarkNavy"))
            }
        }
    }
}

struct AuthDivider: View {
    var body: some View {
        HStack(spacing: AppSpacing.medium) {
            Rectangle()
                .fill(Color("LightBlue"))
                .frame(height: 1)

            Text("or")
                .font(AppTypography.body)
                .foregroundStyle(Color("SecondaryText"))

            Rectangle()
                .fill(Color("LightBlue"))
                .frame(height: 1)
        }
    }
}
