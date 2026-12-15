//
//  ProfileView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 12/12/26.
//

import SwiftUI
import PhotosUI

struct ProfileView: View {
    let onLogout: () -> Void

    @State private var selectedPhoto: PhotosPickerItem?
    @State private var profileImage: UIImage?
    @State private var profileName = "Zuhal"

    @State private var showLogoutConfirmation = false
    @State private var showPersonalInformation = false
    @State private var showChangePassword = false

    private let email = "zuhal@example.com"

    var body: some View {
        ZStack(alignment: .bottom) {
            Color("AppBackground").ignoresSafeArea()
            AuthBottomWave().ignoresSafeArea(edges: .bottom)

            VStack(spacing: 0) {
                profileHeader

                menuSection
                    .padding(.top, 44)

                Spacer()

                logoutButton
                    .padding(.bottom, AppSpacing.xLarge)
            }
            .padding(.horizontal, AppSpacing.large)
            .padding(.top, AppSpacing.xLarge)
        }
        .navigationTitle("Profile")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbarBackground(Color("AppBackground"), for: .navigationBar)
        .navigationDestination(isPresented: $showPersonalInformation) {
            PersonalInformationView(
                profileName: $profileName,
                profileImage: $profileImage,
                selectedPhoto: $selectedPhoto,
                email: email
            )
        }
        .navigationDestination(isPresented: $showChangePassword) {
            ChangePasswordView()
        }
        .onChange(of: selectedPhoto) { _, newPhoto in
            loadProfileImage(from: newPhoto)
        }
        .alert("Log Out?", isPresented: $showLogoutConfirmation) {
            Button("Cancel", role: .cancel) {}

            Button("Log Out", role: .destructive) {
                onLogout()
            }
        } message: {
            Text("Are you sure you want to log out?")
        }
    }

    private var profileHeader: some View {
        VStack(spacing: AppSpacing.medium) {
            ProfileAvatarView(
                image: profileImage,
                selectedPhoto: $selectedPhoto
            )

            Text(profileName)
                .font(AppTypography.largeTitle)
                .foregroundStyle(Color("DarkNavy"))
        }
    }

    private var menuSection: some View {
        VStack(spacing: 0) {
            ProfileMenuRow(
                title: "Personal Information",
                icon: "person.fill"
            ) {
                showPersonalInformation = true
            }

            Divider()
                .overlay(Color("LightBlue"))
                .frame(height: 21)

            ProfileMenuRow(
                title: "Change Password",
                icon: "lock.fill"
            ) {
                showChangePassword = true
            }
        }
        .padding(.horizontal, AppSpacing.medium)
        .background(Color("AppBackground"))
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color("LightBlue"), lineWidth: 1.5)
        }
    }
    
    private var logoutButton: some View {
        Button {
            showLogoutConfirmation = true
        } label: {
            HStack(spacing: AppSpacing.medium) {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                    .font(.system(size: 24, weight: .semibold))

                Text("Log Out")
                    .font(AppTypography.button)
            }
            .foregroundStyle(.red)
            .frame(maxWidth: .infinity)
            .frame(height: 68)
            .background(Color("AppBackground"))
            .clipShape(RoundedRectangle(cornerRadius: 22))
            .overlay {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Color("LightBlue"), lineWidth: 1.5)
            }
        }
        .buttonStyle(.plain)
        .alert("Log Out?", isPresented: $showLogoutConfirmation) {
            Button("Cancel", role: .cancel) {}

            Button("Log Out", role: .destructive) {
                onLogout()
            }
        } message: {
            Text("Are you sure you want to log out?")
        }
    }

    private func loadProfileImage(from photo: PhotosPickerItem?) {
        guard let photo else { return }

        Task {
            guard
                let data = try? await photo.loadTransferable(type: Data.self),
                let image = UIImage(data: data)
            else {
                return
            }

            profileImage = image
        }
    }
}

#Preview {
    NavigationStack {
        ProfileView(onLogout: {})
    }
}
