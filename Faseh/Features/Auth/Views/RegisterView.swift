//
//  RegisterView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 08/12/26.
//

import SwiftUI

struct RegisterView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""

    var body: some View {
        ZStack(alignment: .bottom) {
            Color("AppBackground")
                .ignoresSafeArea()

            AuthBottomWave()
                .ignoresSafeArea(edges: .bottom)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    headerSection

                    formSection
                        .padding(.top, 32)

                    footerSection
                        .padding(.top, 30)
                        .padding(.bottom, 110)
                }
                .padding(.horizontal, 28)
                .padding(.top, 35)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
    }

    private var headerSection: some View {
        VStack(spacing: 18) {
            AuthLogoView()

            VStack(spacing: 12) {
                Text("Create Account")
                    .font(AppTypography.largeTitle)
                    .foregroundStyle(Color("DarkNavy"))

                Text(
                    "Start your English learning\n" + "journey today."
                )
                .font(AppTypography.subtitle)
                .foregroundStyle(Color("SecondaryText"))
                .multilineTextAlignment(.center)
                .lineSpacing(4)
            }
        }
    }

    private var formSection: some View {
        VStack(spacing: 16) {
            AuthTextField(
                placeholder: "Email address",
                type: .email,
                text: $email
            )

            AuthTextField(
                placeholder: "Password",
                type: .password,
                text: $password
            )

            AuthTextField(
                placeholder: "Confirm password",
                type: .password,
                text: $confirmPassword
            )

            AppButton(
                style: .primary,
                action: {
                    // Registration will be implemented later.
                }
            ) {
                Text("Sign Up")
            }

            AuthDivider()
                .padding(.vertical, 2)

            googleButton
        }
    }

    private var googleButton: some View {
        AppButton(
            style: .secondary,
            action: {
                // Google Sign-In will be implemented later.
            }
        ) {
            HStack(spacing: 14) {
                Text("G")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundStyle(Color("PrimaryBlue"))

                Text("Continue with Google")
            }
        }
    }

    private var footerSection: some View {
        HStack(spacing: 6) {
            Text("Already have an account?")
                .foregroundStyle(Color("DarkNavy"))

            Button {
                dismiss()
            } label: {
                Text("Sign In")
                    .fontWeight(.semibold)
                    .foregroundStyle(Color("PrimaryBlue"))
            }
        }
        .font(AppTypography.caption)
    }
}

#Preview {
    NavigationStack {
        RegisterView()
    }
}
