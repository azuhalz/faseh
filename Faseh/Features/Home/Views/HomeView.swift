//
//  HomeView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 10/12/26.
//

import SwiftUI

struct HomeView: View {
    @Environment(AuthViewModel.self) private var authViewModel
    
    @State private var showVocabularyMenu = false
    @State private var showProfile = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Color("AppBackground")
                .ignoresSafeArea()

            AuthBottomWave()
                .ignoresSafeArea(edges: .bottom)

            ScrollView(showsIndicators: false) {
                VStack(spacing: AppSpacing.large) {
                    headerSection

                    learningStreakCard

                    featureSection
                }
                .padding(.horizontal, AppSpacing.large)
                .padding(.top, AppSpacing.xLarge)
                .padding(.bottom, 110)
            }
        }
        .toolbar(.hidden, for: .navigationBar)
        .navigationBarBackButtonHidden(true)
        .navigationDestination(isPresented: $showVocabularyMenu) {
            VocabularyMenuView(
                shouldReturnHome: $showVocabularyMenu
            )
        }
        .navigationDestination(isPresented: $showProfile) {
            ProfileView {
                Task {
                    await authViewModel.signOut()
                }
            }
        }
    }

    private var headerSection: some View {
        HStack {
            Text("Hello, Zuhal 👋")
                .font(AppTypography.title)
                .foregroundStyle(Color("DarkNavy"))

            Spacer()

            Button {
                showProfile = true
            } label: {
                Image(systemName: "person.fill")
                    .font(.system(size: 23))
                    .foregroundStyle(Color("PrimaryBlue"))
                    .frame(width: 52, height: 52)
                    .background(Color("LightBlue"))
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Profile")
        }
    }

    private var learningStreakCard: some View {
        HStack(spacing: AppSpacing.large) {
            Image(systemName: "flame.fill")
                .font(.system(size: 48))
                .foregroundStyle(.orange)

            VStack(alignment: .leading, spacing: AppSpacing.xSmall) {
                Text("Learning Streak")
                    .font(AppTypography.subtitle)
                    .foregroundStyle(Color("DarkNavy"))

                Text("7 days")
                    .font(AppTypography.largeTitle)
                    .foregroundStyle(Color("DarkNavy"))
            }

            Spacer()
        }
        .padding(AppSpacing.large)
        .frame(maxWidth: .infinity)
        .background(Color("LightBlue").opacity(0.75))
        .clipShape(RoundedRectangle(cornerRadius: 24))
    }

    private var featureSection: some View {
        HStack(alignment: .top, spacing: AppSpacing.medium) {
            memorizeVocabularyCard

            practiceSpeakingCard
        }
    }

    private var memorizeVocabularyCard: some View {
        Button {
            showVocabularyMenu = true
        } label: {
            VStack(spacing: AppSpacing.medium) {
                Image(systemName: "book")
                    .font(.system(size: 42))
                    .foregroundStyle(Color("PrimaryBlue"))

                Text("Memorize\nVocabulary")
                    .font(AppTypography.title)
                    .foregroundStyle(Color("DarkNavy"))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Image(systemName: "arrow.right.circle.fill")
                    .font(.system(size: 42))
                    .foregroundStyle(Color("PrimaryBlue"))
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 250)
            .padding(AppSpacing.medium)
            .background(Color("AppBackground"))
            .clipShape(RoundedRectangle(cornerRadius: 24))
            .overlay {
                RoundedRectangle(cornerRadius: 24)
                    .stroke(Color("LightBlue"), lineWidth: 1.5)
            }
            .shadow(
                color: Color("PrimaryBlue").opacity(0.08),
                radius: 10,
                y: 4
            )
        }
        .buttonStyle(.plain)
    }

    private var practiceSpeakingCard: some View {
        VStack(spacing: AppSpacing.medium) {
            Image(systemName: "mic.fill")
                .font(.system(size: 42))
                .foregroundStyle(Color("PrimaryBlue"))

            Text("Practice\nSpeaking")
                .font(AppTypography.title)
                .foregroundStyle(Color("DarkNavy"))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            Text("Coming Soon")
                .font(AppTypography.caption)
                .fontWeight(.semibold)
                .foregroundStyle(Color("PrimaryBlue"))
                .padding(.horizontal, AppSpacing.medium)
                .padding(.vertical, AppSpacing.small)
                .background(Color("LightBlue"))
                .clipShape(Capsule())
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: 250)
        .padding(AppSpacing.medium)
        .background(Color("LightBlue").opacity(0.45))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color("LightBlue"), lineWidth: 1.5)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
}
