//
//  AuthTextField.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 10/12/26.
//

import SwiftUI

enum AuthTextFieldType {
    case name
    case email
    case password
}

struct AuthTextField: View {
    let placeholder: String
    let type: AuthTextFieldType
    var isDisabled = false

    @Binding var text: String
    @State private var isPasswordVisible = false

    private var isPassword: Bool {
        type == .password
    }

    private var iconName: String {
        switch type {
        case .name: "person"
        case .email: "envelope"
        case .password: "lock"
        }
    }

    var body: some View {
        HStack(spacing: AppSpacing.medium) {
            Image(systemName: iconName)
                .font(.system(size: 20))
                .foregroundStyle(Color("SecondaryText"))
                .frame(width: 24)

            Group {
                if isPassword && !isPasswordVisible {
                    SecureField(placeholder, text: $text)
                } else {
                    TextField(placeholder, text: $text)
                }
            }
            .font(AppTypography.body)
            .foregroundStyle(
                isDisabled ? Color("SecondaryText") : Color("DarkNavy")
            )
            .textInputAutocapitalization(
                type == .name ? .words : .never
            )
            .autocorrectionDisabled()
            .keyboardType(keyboardType)
            .disabled(isDisabled)

            if isPassword {
                Button {
                    isPasswordVisible.toggle()
                } label: {
                    Image(
                        systemName: isPasswordVisible
                            ? "eye"
                            : "eye.slash"
                    )
                    .foregroundStyle(Color("SecondaryText"))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(
                    isPasswordVisible ? "Hide password" : "Show password"
                )
            }

            if isDisabled {
                Image(systemName: "lock.fill")
                    .font(.system(size: 14))
                    .foregroundStyle(Color("SecondaryText"))
                    .accessibilityLabel("Read only")
            }
        }
        .padding(.horizontal, AppSpacing.medium)
        .frame(height: 58)
        .background(backgroundColor)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color("LightBlue"), lineWidth: 1.5)
        }
    }

    private var backgroundColor: Color {
        isDisabled
            ? Color("LightBlue").opacity(0.3)
            : Color("AppBackground")
    }

    private var keyboardType: UIKeyboardType {
        switch type {
        case .name: .default
        case .email: .emailAddress
        case .password: .default
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        AuthTextField(
            placeholder: "Enter your name",
            type: .name,
            text: .constant("Zuhal")
        )

        AuthTextField(
            placeholder: "Email address",
            type: .email,
            isDisabled: true,
            text: .constant("zuhal@example.com")
        )
    }
    .padding()
    .background(Color("AppBackground"))
}
