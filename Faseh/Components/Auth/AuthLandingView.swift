//
//  AuthLandingView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 08/12/26.
//

import SwiftUI

struct AuthLandingView: View {
    let title: String
    let subtitle: String
    let emailButtonTitle: String
    let footerText: String
    let footerActionTitle: String

    let onGoogleTap: () -> Void
    let onEmailTap: () -> Void
    let onFooterTap: () -> Void

    var body: some View {
        ZStack(alignment: .bottom) {
            Color("AppBackground")
                .ignoresSafeArea()

            AuthBottomWave()
                .frame(height: 85)
                .ignoresSafeArea(edges: .bottom)

            VStack(spacing: 0) {
                headerSection

                Spacer(minLength: AppSpacing.xxLarge)

                actionSection

                footerSection
                    .padding(.top, AppSpacing.large)
                    .padding(.bottom, AppSpacing.xxLarge)
            }
            .padding(.horizontal, 28)
            .padding(.top, AppSpacing.xxLarge)
        }
        .foregroundStyle(Color("DarkNavy"))
    }

    private var headerSection: some View {
        VStack(spacing: AppSpacing.large) {
            AuthLogoView()

            VStack(spacing: AppSpacing.medium) {
                Text(title)
                    .font(AppTypography.largeTitle)
                    .foregroundStyle(Color("DarkNavy"))
                    .multilineTextAlignment(.center)

                Text(subtitle)
                    .font(AppTypography.subtitle)
                    .foregroundStyle(Color("SecondaryText"))
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.top, AppSpacing.xxLarge)
    }

    private var actionSection: some View {
        VStack(spacing: AppSpacing.medium) {
            AuthGoogleButton(action: onGoogleTap)

            AuthDivider()

            AuthEmailButton(
                title: emailButtonTitle,
                action: onEmailTap
            )
        }
    }

    private var footerSection: some View {
        HStack(spacing: 6) {
            Text(footerText)
                .foregroundStyle(Color("SecondaryText"))

            Button(action: onFooterTap) {
                Text(footerActionTitle)
                    .fontWeight(.semibold)
                    .foregroundStyle(Color("PrimaryBlue"))
            }
            .buttonStyle(.plain)
        }
        .font(AppTypography.caption)
        .padding(.top, AppSpacing.small)
    }
}

#Preview("Login Layout") {
    AuthLandingView(
        title: "Welcome Back",
        subtitle: "Sign in to continue your\nEnglish learning journey",
        emailButtonTitle: "Sign In with Email",
        footerText: "Don't have an account?",
        footerActionTitle: "Sign Up",
        onGoogleTap: {},
        onEmailTap: {},
        onFooterTap: {}
    )
}

#Preview("Register Layout") {
    AuthLandingView(
        title: "Create Account",
        subtitle: "Start your English learning\njourney today",
        emailButtonTitle: "Sign Up with Email",
        footerText: "Already have an account?",
        footerActionTitle: "Sign In",
        onGoogleTap: {},
        onEmailTap: {},
        onFooterTap: {}
    )
}

