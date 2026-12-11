
//
//  SessionResultView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 11/12/26.
//

import SwiftUI

struct SessionResultView: View {

    let onBackToHome: () -> Void

    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()

            VStack(spacing: AppSpacing.xLarge) {
                Spacer()

                resultHeader

                resultGrid

                Spacer()

                backToHomeButton
            }
            .padding(.horizontal, AppSpacing.large)
            .padding(.vertical, AppSpacing.xLarge)
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Header

    private var resultHeader: some View {
        VStack(spacing: AppSpacing.medium) {
            Image(systemName: "list.bullet.clipboard.fill")
                .font(.system(size: 100))
                .foregroundStyle(Color("PrimaryBlue"))

            Text("Session Completed!")
                .font(AppTypography.title)
                .foregroundStyle(Color("DarkNavy"))

            Text("Great job! Keep learning every day.")
                .font(AppTypography.body)
                .foregroundStyle(Color("SecondaryText"))
                .multilineTextAlignment(.center)
        }
    }

    // MARK: - Result Grid

    private var resultGrid: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: AppSpacing.medium),
                GridItem(.flexible(), spacing: AppSpacing.medium)
            ],
            spacing: AppSpacing.medium
        ) {
            resultCard(
                value: "12 min",
                title: "Duration",
                icon: "clock"
            )

            resultCard(
                value: "95%",
                title: "Accuracy",
                icon: "target"
            )

            resultCard(
                value: "14",
                title: "New Words",
                icon: "sparkles"
            )

            resultCard(
                value: "6",
                title: "Review",
                icon: "arrow.clockwise"
            )
        }
    }

    private func resultCard(
        value: String,
        title: String,
        icon: String
    ) -> some View {
        VStack(spacing: AppSpacing.small) {
            Image(systemName: icon)
                .font(.system(size: 25))
                .foregroundStyle(Color("PrimaryBlue"))

            Text(value)
                .font(.system(size: 27, weight: .bold))
                .foregroundStyle(Color("DarkNavy"))

            Text(title)
                .font(AppTypography.caption)
                .foregroundStyle(Color("SecondaryText"))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 140)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22)
                .stroke(Color("LightBlue"), lineWidth: 1.5)
        }
    }

    // MARK: - Back to Home

    private var backToHomeButton: some View {
        AppButton(
            style: .primary,
            action: onBackToHome
        ) {
            Text("Back to Home")
        }
    }
}

#Preview {
    NavigationStack {
        SessionResultView(onBackToHome: {})
    }
}
