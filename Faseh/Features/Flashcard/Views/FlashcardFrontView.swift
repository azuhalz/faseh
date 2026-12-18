//
//  FlashcardFrontView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 11/12/26.
//

import SwiftUI

struct FlashcardFrontView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var isRevealed = false

    let word: StudySessionWord
    let currentNumber: Int
    let totalWords: Int
    let onRatingSelected: (String) async -> Bool

    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()

            VStack(spacing: AppSpacing.large) {
                headerSection

                flashcard
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .padding(.horizontal, AppSpacing.large)
            .padding(.top, AppSpacing.medium)
            .padding(.bottom, AppSpacing.large)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.medium) {
            HStack {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .font(.system(size: 25, weight: .medium))
                        .foregroundStyle(Color("DarkNavy"))
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(.plain)

                Spacer()
            }

            HStack {
                Text("\(currentNumber) / \(totalWords)")
                    .font(AppTypography.subtitle)
                    .fontWeight(.bold)
                    .foregroundStyle(Color("DarkNavy"))

                Spacer()

                Text(word.wordType == "new" ? "New" : "Review")
                    .font(AppTypography.caption)
                    .fontWeight(.semibold)
                    .foregroundStyle(.white)
                    .padding(.horizontal, AppSpacing.medium)
                    .padding(.vertical, AppSpacing.xSmall)
                    .background(
                        word.wordType == "new" ? Color.green : Color.orange
                    )
                    .clipShape(Capsule())
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color("LightBlue"))

                    Capsule()
                        .fill(Color("PrimaryBlue"))
                        .frame(
                            width: geometry.size.width
                                * CGFloat(currentNumber)
                                / CGFloat(max(totalWords, 1))
                        )
                }
            }
            .frame(height: 12)
        }
    }

    // MARK: - Flashcard

    private var flashcard: some View {
        ZStack {
            if isRevealed {
                FlashcardBackView(
                    word: word,
                    onRatingSelected: submitRating
                )
                .rotation3DEffect(
                    .degrees(180),
                    axis: (x: 0, y: 1, z: 0)
                )
            } else {
                frontFace
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 30))
        .overlay {
            RoundedRectangle(cornerRadius: 30)
                .stroke(Color("LightBlue"), lineWidth: 1.5)
        }
        .shadow(
            color: Color("PrimaryBlue").opacity(0.08),
            radius: 12,
            y: 5
        )
        .rotation3DEffect(
            .degrees(isRevealed ? 180 : 0),
            axis: (x: 0, y: 1, z: 0),
            perspective: 0.5
        )
    }

    // MARK: - Front Face

    private var frontFace: some View {
        Button {
            flipCard()
        } label: {
            VStack(spacing: AppSpacing.xLarge) {
                Spacer()

                Text(word.word)
                    .font(.system(size: 76, weight: .bold))
                    .foregroundStyle(Color("DarkNavy"))
                    .multilineTextAlignment(.center)
                    .minimumScaleFactor(0.5)
                    .lineLimit(2)

                Spacer()

                Text("Tap to reveal meaning")
                    .font(AppTypography.subtitle)
                    .foregroundStyle(Color("SecondaryText"))
                    .padding(.bottom, 40)
            }
            .padding(AppSpacing.large)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Flip Animation

    private func flipCard() {
        withAnimation(
            .spring(
                response: 0.6,
                dampingFraction: 0.8
            )
        ) {
            isRevealed = true
        }
    }

    // MARK: - Submit Rating

    private func submitRating(_ rating: String) async -> Bool {
        let didSubmit = await onRatingSelected(rating)

        if didSubmit {
            withAnimation(
                .spring(
                    response: 0.6,
                    dampingFraction: 0.8
                )
            ) {
                isRevealed = false
            }
        }

        return didSubmit
    }
}
