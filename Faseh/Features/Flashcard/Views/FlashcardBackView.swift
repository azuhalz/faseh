//
//  FlashcardBackView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 11/12/26.
//

import SwiftUI

struct FlashcardBackView: View {

    @State private var selectedRating: FlashcardRating?

    let onRatingSelected: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            wordInformationSection

            Spacer(minLength: AppSpacing.large)

            ratingSection
        }
        .padding(AppSpacing.medium)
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
    }

    // MARK: - Word Information

    private var wordInformationSection: some View {
        VStack(spacing: AppSpacing.large) {
            VStack(spacing: AppSpacing.xSmall) {
                Text("Mobil")
                    .font(.system(size: 48, weight: .bold))
                    .foregroundStyle(Color("DarkNavy"))

                Text("Noun • Kata Benda")
                    .font(AppTypography.subtitle)
                    .foregroundStyle(Color("SecondaryText"))
            }

            exampleSection
        }
    }

    private var exampleSection: some View {
        VStack(spacing: AppSpacing.small) {
            Text("Your car is blue.")
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Color("DarkNavy"))
                .multilineTextAlignment(.center)

            Text("Mobilmu berwarna biru.")
                .font(.system(size: 17))
                .italic()
                .foregroundStyle(Color("DarkNavy"))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, AppSpacing.large)
        .padding(.horizontal, AppSpacing.medium)
        .background(Color("LightBlue").opacity(0.55))
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    // MARK: - Rating

    private var ratingSection: some View {
        VStack(spacing: AppSpacing.medium) {
            Text("How well did you remember?")
                .font(AppTypography.subtitle)
                .fontWeight(.semibold)
                .foregroundStyle(Color("DarkNavy"))
                .multilineTextAlignment(.center)

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: AppSpacing.medium),
                    GridItem(.flexible(), spacing: AppSpacing.medium)
                ],
                spacing: AppSpacing.medium
            ) {
                ForEach(FlashcardRating.allCases) { rating in
                    ratingButton(rating)
                }
            }
        }
    }

    private func ratingButton(_ rating: FlashcardRating) -> some View {
        Button {
            selectedRating = rating
            onRatingSelected()
        } label: {
            VStack(spacing: AppSpacing.xSmall) {
                Text(rating.title)
                    .font(.system(size: 19, weight: .semibold))

                Text(rating.interval)
                    .font(.system(size: 17, weight: .medium))
            }
            .foregroundStyle(rating.foregroundColor)
            .frame(maxWidth: .infinity)
            .frame(height: 100)
            .background(rating.backgroundColor)
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(
                        selectedRating == rating
                            ? rating.foregroundColor
                            : .clear,
                        lineWidth: 2
                    )
            }
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Flashcard Rating

private enum FlashcardRating: String, CaseIterable, Identifiable {
    case again
    case hard
    case good
    case easy

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .again: "Again"
        case .hard: "Hard"
        case .good: "Good"
        case .easy: "Easy"
        }
    }

    var interval: String {
        switch self {
        case .again: "1 day"
        case .hard: "2 days"
        case .good: "7 days"
        case .easy: "30 days"
        }
    }

    var foregroundColor: Color {
        switch self {
        case .again: .red
        case .hard: .orange
        case .good: .green
        case .easy: .blue
        }
    }

    var backgroundColor: Color {
        switch self {
        case .again: Color.red.opacity(0.12)
        case .hard: Color.orange.opacity(0.13)
        case .good: Color.green.opacity(0.12)
        case .easy: Color.blue.opacity(0.12)
        }
    }
}

#Preview {
    FlashcardBackView(onRatingSelected: {})
        .padding()
        .background(Color("AppBackground"))
}
