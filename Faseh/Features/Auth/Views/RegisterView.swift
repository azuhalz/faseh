//
//  RegisterView.swift
//  Faseh
//

import SwiftUI

struct RegisterView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        AuthLandingView(
            title: "Create Account",
            subtitle: "Start your English learning\njourney today.",
            isRegister: true,
            footerText: "Already have an account?",
            footerActionTitle: "Sign In",
            onGoogleTap: {
                // Google Sign-In will be implemented later.
            },
            onEmailTap: {
                // Email registration will be implemented later.
            },
            onFooterTap: {
                dismiss()
            }
        )
    }
}

#Preview {
    NavigationStack {
        RegisterView()
    }
}
