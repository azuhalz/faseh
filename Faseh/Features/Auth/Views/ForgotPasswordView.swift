//
//  ForgotPasswordView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 10/12/26.
//

import SwiftUI

struct ForgotPasswordView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""

    var body: some View {
        ZStack(alignment: .bottom) {
            Color("AppBackground")
                .ignoresSafeArea()

            AuthBottomWave()
                .ignoresSafeArea(edges: .bottom)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    AuthLogoView()
                        .padding(.top, 35)

                    VStack(spacing: 12) {
                        Text("Forgot Password?")
                            .font(AppTypography.largeTitle)
                            .foregroundStyle(Color("DarkNavy"))

                        Text(
                            "Enter your email address to reset\n"
                                + "your password."
                        )
                        .font(AppTypography.subtitle)
                        .foregroundStyle(Color("SecondaryText"))
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                    }
                    .padding(.top, 18)

                    VStack(spacing: 20) {
                        AuthTextField(
                            placeholder: "Email address",
                            type: .email,
                            text: $email
                        )

                        AppButton(
                            style: .primary,
                            action: {
                                // Password reset will be implemented later.
                            }
                        ) {
                            Text("Send Reset Link")
                        }
                    }
                    .padding(.top, 32)

                    Button {
                        dismiss()
                    } label: {
                        Text("Back to Sign In")
                            .font(AppTypography.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(Color("PrimaryBlue"))
                    }
                    .padding(.top, 28)
                    .padding(.bottom, 110)
                }
                .padding(.horizontal, 28)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
    }
}

#Preview {
    NavigationStack {
        ForgotPasswordView()
    }
}
