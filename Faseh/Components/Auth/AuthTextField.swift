//
//  AuthTextField.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 10/12/26.
//


import SwiftUI

enum AuthTextFieldType {
    case email
    case password
}

struct AuthTextField: View {
    let placeholder: String
    let type: AuthTextFieldType

    @Binding var text: String

    @State private var isPasswordVisible = false

    private var isPassword: Bool {
        type == .password
    }

    private var iconName: String {
        isPassword ? "lock" : "envelope"
    }

    var body: some View {
        HStack(spacing: AppSpacing.medium) {
            Image(systemName: iconName)
                .font(.system(size: 20))
                .foregroundStyle(Color("DarkNavy"))
                .frame(width: 24)

            Group {
                if isPassword && !isPasswordVisible {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                }
            }
            .font(AppTypography.body)
            .foregroundStyle(Color("DarkNavy"))
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .keyboardType(
                type == .email ? .emailAddress : .default
            )

            if isPassword {
                Button {
                    isPasswordVisible.toggle()
                } label: {
                    Image(
                        systemName: isPasswordVisible
                            ? "eye"
                            : "eye.slash"
                    )
                    .font(.system(size: 18))
                    .foregroundStyle(Color("SecondaryText"))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    isPasswordVisible
                        ? "Hide password"
                        : "Show password"
                )
            }
        }
        .padding(.horizontal, AppSpacing.medium)
        .frame(height: 58)
        .background(Color("AppBackground"))
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color("LightBlue"), lineWidth: 1.5)
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        AuthTextField(
            placeholder: "Email address",
            type: .email,
            text: .constant("")
        )

        AuthTextField(
            placeholder: "Password",
            type: .password,
            text: .constant("")
        )

        AuthTextField(
            placeholder: "Confirm password",
            type: .password,
            text: .constant("")
        )
    }
    .padding()
    .background(Color("AppBackground"))
}
