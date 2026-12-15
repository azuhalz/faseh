//
//  LoginView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 08/12/26.
//

import SwiftUI

struct LoginView: View {
    @Environment(AuthViewModel.self) private var authViewModel

    @State private var email = ""
    @State private var password = ""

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
        .alert("Authentication", isPresented: errorAlertPresented) {
            Button("OK", role: .cancel) {
                authViewModel.errorMessage = nil
            }
        } message: {
            Text(authViewModel.errorMessage ?? "")
        }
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

            HStack {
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

            AppButton(style: .primary) {
                Task {
                    await authViewModel.signIn(
                        email: email.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ),
                        password: password
                    )
                }
            } label: {
                HStack(spacing: 10) {
                    if authViewModel.isLoading {
                        ProgressView()
                            .tint(.white)
                    }

                    Text("Sign In")
                }
            }
            .disabled(authViewModel.isLoading)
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

    private var errorAlertPresented: Binding<Bool> {
        Binding(
            get: { authViewModel.errorMessage != nil },
            set: { if !$0 { authViewModel.errorMessage = nil } }
        )
    }
}

#Preview {
    NavigationStack {
        LoginView()
            .environment(AuthViewModel())
    }
}
