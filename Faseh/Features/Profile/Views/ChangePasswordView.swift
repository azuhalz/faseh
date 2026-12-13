//
//  ChangePasswordView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 13/12/26.
//

import SwiftUI

struct ChangePasswordView: View {
    @Environment(\.dismiss) private var dismiss

    @State private var currentPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""

    @State private var showAlert = false
    @State private var alertMessage = ""

    var body: some View {
        ZStack(alignment: .bottom) {
            Color("AppBackground").ignoresSafeArea()
            AuthBottomWave().ignoresSafeArea(edges: .bottom)

            VStack(spacing: AppSpacing.large) {
                VStack(spacing: AppSpacing.large) {
                    passwordField(
                        "Current Password",
                        placeholder: "Enter your current password",
                        text: $currentPassword
                    )

                    passwordField(
                        "New Password",
                        placeholder: "Enter new password",
                        text: $newPassword
                    )

                    passwordField(
                        "Confirm New Password",
                        placeholder: "Confirm new password",
                        text: $confirmPassword
                    )
                }
                .padding(.top, AppSpacing.xxLarge)

                ProfileFormActions(
                    onCancel: { dismiss() },
                    onSave: savePassword
                )
                .padding(.top, AppSpacing.xLarge)

                Spacer()
            }
            .padding(.horizontal, AppSpacing.large)
        }
        .navigationTitle("Change Password")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Change Password", isPresented: $showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }

    private func passwordField(
        _ title: String,
        placeholder: String,
        text: Binding<String>
    ) -> some View {
        VStack(alignment: .leading, spacing: AppSpacing.small) {
            Text(title)
                .font(AppTypography.button)
                .foregroundStyle(Color("DarkNavy"))

            AuthTextField(
                placeholder: placeholder,
                type: .password,
                text: text
            )
        }
    }

    private func savePassword() {
        guard !currentPassword.isEmpty,
              !newPassword.isEmpty,
              !confirmPassword.isEmpty else {
            alertMessage = "Please fill in all fields."
            showAlert = true
            return
        }

        guard newPassword == confirmPassword else {
            alertMessage = "New passwords do not match."
            showAlert = true
            return
        }

        alertMessage = "Password update will be available when authentication is connected."
        showAlert = true
    }
}

#Preview {
    NavigationStack {
        ChangePasswordView()
    }
}
