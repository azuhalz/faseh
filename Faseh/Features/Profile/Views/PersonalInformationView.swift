//
//  PersonalInformationView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 13/12/26.
//

import SwiftUI
import PhotosUI

struct PersonalInformationView: View {
    @Environment(\.dismiss) private var dismiss

    @Binding var profileName: String
    @Binding var profileImage: UIImage?
    @Binding var selectedPhoto: PhotosPickerItem?

    let email: String

    @State private var originalName = ""

    var body: some View {
        ZStack(alignment: .bottom) {
            Color("AppBackground").ignoresSafeArea()
            AuthBottomWave().ignoresSafeArea(edges: .bottom)

            VStack(spacing: AppSpacing.large) {
                ProfileAvatarView(
                    image: profileImage,
                    selectedPhoto: $selectedPhoto
                )
                .padding(.top, AppSpacing.xLarge)

                VStack(alignment: .leading, spacing: AppSpacing.medium) {
                    fieldSection("Name") {
                        AuthTextField(
                            placeholder: "Enter your name",
                            type: .name,
                            text: $profileName
                        )
                    }

                    fieldSection("Email") {
                        AuthTextField(
                            placeholder: "Email address",
                            type: .email,
                            isDisabled: true,
                            text: .constant(email)
                        )
                    }
                }

                ProfileFormActions(
                    onCancel: cancelChanges,
                    onSave: { dismiss() }
                )
                .padding(.top, AppSpacing.large)

                Spacer()
            }
            .padding(.horizontal, AppSpacing.large)
        }
        .navigationTitle("Personal Information")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            originalName = profileName
        }
    }

    private func fieldSection<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.small) {
            Text(title)
                .font(AppTypography.button)
                .foregroundStyle(Color("DarkNavy"))

            content()
        }
    }

    private func cancelChanges() {
        profileName = originalName
        dismiss()
    }
}

#Preview {
    NavigationStack {
        PersonalInformationView(
            profileName: .constant("Zuhal"),
            profileImage: .constant(nil),
            selectedPhoto: .constant(nil),
            email: "zuhal@example.com"
        )
    }
}
