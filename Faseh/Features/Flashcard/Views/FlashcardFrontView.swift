//
//  FlashcardFrontView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 11/12/26.
//

import SwiftUI

struct FlashcardFrontView: View {

    @Environment(\.dismiss) private var dismiss

    private let currentWord = "Car"

    var body: some View {
        ZStack {
            Color("AppBackground")
                .ignoresSafeArea()

            VStack(spacing: 0) {
                headerSection

                flashcard
                    .padding(.top, AppSpacing.xLarge)
                    .padding(.bottom, AppSpacing.xxLarge)
            }
            .padding(.horizontal, AppSpacing.large)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
    }
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: AppSpacing.medium) {
            closeButton

            progressInformation

            progressBar
        }
        .padding(.top, AppSpacing.medium)
    }

    private var closeButton: some View {
        HStack {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 25, weight: .medium))
                    .foregroundStyle(Color("DarkNavy"))
                    .frame(width: 32, height: 32)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Close study session")

            Spacer()
        }
    }

    private var progressInformation: some View {
        HStack {
            Text("1 / 20")
                .font(AppTypography.subtitle)
                .fontWeight(.bold)
                .foregroundStyle(Color("DarkNavy"))

            Spacer()

            Text("New")
                .font(AppTypography.caption)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .padding(.horizontal, AppSpacing.medium)
                .padding(.vertical, AppSpacing.xSmall)
                .background(Color.green)
                .clipShape(Capsule())
        }
    }

    private var progressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color("LightBlue"))

                Capsule()
                    .fill(Color("PrimaryBlue"))
                    .frame(width: geometry.size.width / 20)
            }
        }
        .frame(height: 12)
    }

    private var flashcard: some View {
        VStack(spacing: AppSpacing.xLarge) {
            Spacer()
            
            Text(currentWord)
                .font(.system(size: 76, weight: .bold))
                .foregroundStyle(Color("DarkNavy"))
            
            Spacer()

            Text("Tap to reveal meaning")
                .font(AppTypography.subtitle)
                .foregroundStyle(Color("SecondaryText"))
                .padding(.bottom, 40)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(AppSpacing.large)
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
}

#Preview {
    NavigationStack {
        FlashcardFrontView()
    }
}

