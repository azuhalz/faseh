//
//  AuthButtons.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 08/12/26.
//

import SwiftUI

struct AuthGoogleButton: View {
    let action: () -> Void

    var body: some View {
        AppButton(style: .primary, action: action) {
            HStack(spacing: AppSpacing.medium) {
                Text("G")
                    .font(.system(size: 25, weight: .bold))

                Text("Continue with Google")
            }
        }
    }
}

struct AuthEmailButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        AppButton(style: .secondary, action: action) {
            Label(title, systemImage: "envelope")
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

