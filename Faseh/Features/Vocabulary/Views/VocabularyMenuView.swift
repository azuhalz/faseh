//
//  VocabularyMenuView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 10/12/26.
//

import SwiftUI

struct VocabularyMenuView: View {
    @Binding var shouldReturnHome: Bool

    @State private var viewModel = VocabularyViewModel()

    @State private var navigateToFlashcardFront = false
    @State private var navigateToSessionResult = false
    @State private var showingAlert = false

    @State private var alertTitle = ""
    @State private var alertMessage = ""

    var body: some View {
        ZStack(alignment: .bottom) {
            Color("AppBackground")
                .ignoresSafeArea()

            AuthBottomWave()
                .ignoresSafeArea(edges: .bottom)

            VStack(spacing: 0) {
                trophySection
                    .padding(.top, AppSpacing.xxLarge)

                totalWordsSection
                    .padding(.top, AppSpacing.xxLarge)

                Spacer()

                startStudyButton
                    .padding(.bottom, AppSpacing.xxLarge)
            }
            .padding(.horizontal, AppSpacing.large)
            .padding(.bottom, AppSpacing.large)
        }
        .navigationTitle("Vocabulary")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(
            Color("AppBackground"),
            for: .navigationBar
        )
        .navigationDestination(isPresented: $navigateToFlashcardFront) {
            if let word = viewModel.currentWord {
                FlashcardFrontView(
                    word: word,
                    currentNumber: word.position,
                    totalWords: viewModel.totalSessionWords
                ) { rating in
                    let didSubmit = await viewModel.submitCurrentWordRating(rating)

                    if didSubmit && viewModel.isSessionCompleted {
                        navigateToSessionResult = true
                    } else if !didSubmit {
                        alertTitle = "Unable to Save Rating"
                        alertMessage = viewModel.ratingErrorMessage
                            ?? "Please try again."
                        showingAlert = true
                    }

                    return didSubmit
                }
            } else {
                ProgressView()
            }
        }
        .navigationDestination(isPresented: $navigateToSessionResult) {
            SessionResultView {
                shouldReturnHome = false
            }
        }
        .alert(
            alertTitle,
            isPresented: $showingAlert
        ) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
        .task {
            await viewModel.loadLearnedWordsCount()
        }
    }

    // MARK: - Trophy

    private var trophySection: some View {
        ZStack {
            Image(systemName: "sparkle")
                .font(.system(size: 30))
                .foregroundStyle(Color("PrimaryBlue"))
                .offset(x: -105, y: -30)

            Image(systemName: "sparkle")
                .font(.system(size: 34))
                .foregroundStyle(.orange)
                .offset(x: 110, y: -25)

            Image(systemName: "sparkle")
                .font(.system(size: 34))
                .foregroundStyle(.orange)
                .offset(x: -100, y: 25)

            Image(systemName: "sparkle")
                .font(.system(size: 30))
                .foregroundStyle(Color("PrimaryBlue"))
                .offset(x: 100, y: 25)

            Image(systemName: "trophy.fill")
                .symbolRenderingMode(.palette)
                .foregroundStyle(
                    Color("PrimaryBlue"),
                    Color("LightBlue")
                )
                .font(.system(size: 125))
        }
        .frame(maxWidth: .infinity)
        .frame(height: 190)
        .accessibilityLabel("Trophy")
    }

    // MARK: - Total Words

    private var totalWordsSection: some View {
        VStack(spacing: AppSpacing.medium) {
            Text("Total Words Learned")
                .font(AppTypography.title)
                .foregroundStyle(Color("DarkNavy"))

            if viewModel.isLoading {
                ProgressView()
                    .tint(Color("PrimaryBlue"))
                    .frame(height: 58)

            } else if viewModel.errorMessage != nil {
                VStack(spacing: AppSpacing.small) {
                    Text("Unable to load")
                        .font(AppTypography.subtitle)
                        .foregroundStyle(Color("SecondaryText"))

                    Button("Try Again") {
                        Task {
                            await viewModel.loadLearnedWordsCount()
                        }
                    }
                    .font(AppTypography.caption)
                    .foregroundStyle(Color("PrimaryBlue"))
                }
                .frame(height: 58)

            } else {
                Text(viewModel.learnedWordsCount.formatted())
                    .font(.system(size: 48, weight: .bold))
                    .foregroundStyle(Color("DarkNavy"))
            }
        }
    }

    // MARK: - Start Study

    private var startStudyButton: some View {
        AppButton(
            style: .primary,
            horizontalPadding: AppSpacing.small,
            verticalPadding: AppSpacing.medium,
            action: {
                Task {
                    let didStart = await viewModel.startStudySession()

                    if didStart {
                        navigateToFlashcardFront = true
                    } else {
                        alertTitle = "Unable to Start Study"
                        alertMessage = viewModel.startStudyErrorMessage
                            ?? "Please try again."
                        showingAlert = true
                    }
                }
            }
        ) {
            VStack(spacing: AppSpacing.xSmall) {
                if viewModel.isStartingStudy {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text("Start Study")
                    Text("(20 Words)")
                }
            }
            .font(AppTypography.title)
        }
        .disabled(viewModel.isStartingStudy)
    }
}

#Preview {
    NavigationStack {
        VocabularyMenuView(
            shouldReturnHome: .constant(true)
        )
    }
}
