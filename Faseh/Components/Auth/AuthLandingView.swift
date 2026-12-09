//
//  AuthLandingView.swift
//  Faseh
//

import SwiftUI

struct AuthLandingView: View {
    let title: String
    let subtitle: String
    let isRegister: Bool
    let footerText: String
    let footerActionTitle: String
    let onGoogleTap: () -> Void
    let onEmailTap: () -> Void
    let onFooterTap: () -> Void

    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var rememberMe = false
    @State private var passwordVisible = false
    @State private var confirmPasswordVisible = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Color("AppBackground")
                .ignoresSafeArea()

            AuthBottomWave()
                .frame(height: 85)
                .ignoresSafeArea(edges: .bottom)

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    headerSection

                    formSection
                        .padding(.top, 24)

                    footerSection
                        .padding(.top, 24)
                        .padding(.bottom, 105)
                }
                .padding(.horizontal, 28)
                .padding(.top, 8)
                .frame(maxWidth: 480)
                .frame(maxWidth: .infinity)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .foregroundStyle(Color("DarkNavy"))
        .toolbar(.hidden, for: .navigationBar)
    }

    private var headerSection: some View {
        VStack(spacing: 8) {
            AuthLogoView()
                .frame(height: 82)

            Text(title)
                .font(AppTypography.largeTitle)
                .foregroundStyle(Color("DarkNavy"))
                .multilineTextAlignment(.center)

            Text(subtitle)
                .font(AppTypography.subtitle)
                .foregroundStyle(Color("SecondaryText"))
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var formSection: some View {
        VStack(spacing: 14) {
            AuthTextField(icon: "envelope", placeholder: "Email address", text: $email)
                .textInputAutocapitalization(.never)
                .keyboardType(.emailAddress)
                .autocorrectionDisabled()

            passwordField(
                placeholder: "Password",
                text: $password,
                isVisible: $passwordVisible
            )

            if isRegister {
                passwordField(
                    placeholder: "Confirm password",
                    text: $confirmPassword,
                    isVisible: $confirmPasswordVisible
                )
            } else {
                HStack {
                    Button {
                        rememberMe.toggle()
                    } label: {
                        HStack(spacing: 9) {
                            Image(systemName: rememberMe ? "checkmark.square.fill" : "square")
                                .font(.system(size: 21))
                                .foregroundStyle(rememberMe ? Color("PrimaryBlue") : Color("LightBlue"))
                            Text("Remember me")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Color("DarkNavy"))
                        }
                    }
                    .buttonStyle(.plain)

                    Spacer()

                    Button("Forgot password?") {}
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color("PrimaryBlue"))
                }
                .padding(.top, 1)
            }

            AppButton(style: .primary, action: onEmailTap) {
                Text(isRegister ? "Sign Up" : "Sign In")
            }
            .padding(.top, 10)

            AuthDivider()
                .padding(.top, 2)

            AuthGoogleButton(action: onGoogleTap)
        }
    }

    private func passwordField(
        placeholder: String,
        text: Binding<String>,
        isVisible: Binding<Bool>
    ) -> some View {
        HStack(spacing: 14) {
            Image(systemName: "lock")
                .font(.system(size: 21, weight: .medium))
                .foregroundStyle(Color("DarkNavy"))
                .frame(width: 24)

            Group {
                if isVisible.wrappedValue {
                    TextField(placeholder, text: text)
                } else {
                    SecureField(placeholder, text: text)
                }
            }
            .font(.system(size: 16))
            .foregroundStyle(Color("DarkNavy"))
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()

            Button {
                isVisible.wrappedValue.toggle()
            } label: {
                Image(systemName: isVisible.wrappedValue ? "eye" : "eye.slash")
                    .font(.system(size: 18))
                    .foregroundStyle(Color("SecondaryText"))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(isVisible.wrappedValue ? "Hide password" : "Show password")
        }
        .padding(.horizontal, 18)
        .frame(height: 58)
        .background(Color("AppBackground"))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color("LightBlue"), lineWidth: 1.5)
        }
    }

    private var footerSection: some View {
        HStack(spacing: 6) {
            Text(footerText)
                .foregroundStyle(Color("DarkNavy"))

            Button(action: onFooterTap) {
                Text(footerActionTitle)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color("PrimaryBlue"))
            }
            .buttonStyle(.plain)
        }
        .font(AppTypography.caption)
        .frame(maxWidth: .infinity)
    }
}

private struct AuthTextField: View {
    let icon: String
    let placeholder: String
    @Binding var text: String

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 21, weight: .medium))
                .foregroundStyle(Color("DarkNavy"))
                .frame(width: 24)

            TextField(placeholder, text: $text)
                .font(.system(size: 16))
                .foregroundStyle(Color("DarkNavy"))
        }
        .padding(.horizontal, 18)
        .frame(height: 58)
        .background(Color("AppBackground"))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color("LightBlue"), lineWidth: 1.5)
        }
    }
}

#Preview("Login Layout") {
    NavigationStack {
        AuthLandingView(
            title: "Sign In",
            subtitle: "Welcome back! Please sign in\nto continue your learning journey.",
            isRegister: false,
            footerText: "Don't have an account?",
            footerActionTitle: "Sign Up",
            onGoogleTap: {},
            onEmailTap: {},
            onFooterTap: {}
        )
    }
}

#Preview("Register Layout") {
    NavigationStack {
        AuthLandingView(
            title: "Create Account",
            subtitle: "Start your English learning\njourney today.",
            isRegister: true,
            footerText: "Already have an account?",
            footerActionTitle: "Sign In",
            onGoogleTap: {},
            onEmailTap: {},
            onFooterTap: {}
        )
    }
}
