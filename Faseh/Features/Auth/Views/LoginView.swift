//
//  LoginView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 08/12/26.
//

import SwiftUI

struct LoginView: View {
    @State private var email = ""
    @State private var password = ""
    @State private var rememberMe = false
    @State private var navigateToHome = false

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
                Text("Sign In")
                    .font(AppTypography.largeTitle)
                    .foregroundStyle(Color("DarkNavy"))

                Text(
                    "Welcome back! Please sign in\n"
                        + "to continue your learning journey."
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

            rememberAndForgotSection

            AppButton(style: .primary) {
                navigateToHome = true
            } label: {
                Text("Sign In")
            }
            .navigationDestination(isPresented: $navigateToHome) {
                HomeView()
            }

            AuthDivider()
                .padding(.vertical, 2)

            googleButton
        }
    }

    private var rememberAndForgotSection: some View {
        HStack {
            Button {
                rememberMe.toggle()
            } label: {
                HStack(spacing: 8) {
                    Image(
                        systemName: rememberMe
                            ? "checkmark.square.fill"
                            : "square"
                    )
                    .font(.system(size: 20))
                    .foregroundStyle(Color("PrimaryBlue"))

                    Text("Remember me")
                        .font(AppTypography.caption)
                        .foregroundStyle(Color("DarkNavy"))
                }
            }
            .buttonStyle(.plain)

            Spacer()

            NavigationLink {
                ForgotPasswordView()
            } label: {
                Text("Forgot password?")
                    .font(AppTypography.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(Color("PrimaryBlue"))
            }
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
                    .font(AppTypography.title)
                    .foregroundStyle(Color("PrimaryBlue"))

                Text("Continue with Google")
            }
        }
    }

    private var footerSection: some View {
        HStack(spacing: 6) {
            Text("Don't have an account?")
                .foregroundStyle(Color("DarkNavy"))

            NavigationLink {
                RegisterView()
            } label: {
                Text("Sign Up")
                    .fontWeight(.semibold)
                    .foregroundStyle(Color("PrimaryBlue"))
            }
        }
        .font(AppTypography.caption)
    }
}

#Preview {
    NavigationStack {
        LoginView()
    }
}
