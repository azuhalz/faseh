//
//  LoginView.swift
//  Faseh
//

import SwiftUI

struct LoginView: View {
    @State private var showRegister = false

    var body: some View {
        AuthLandingView(
            title: "Sign In",
            subtitle: "Welcome back! Please sign in\nto continue your learning journey.",
            isRegister: false,
            footerText: "Don't have an account?",
            footerActionTitle: "Sign Up",
            onGoogleTap: {
                // Google Sign-In will be implemented later.
            },
            onEmailTap: {
                // Email login will be implemented later.
            },
            onFooterTap: {
                showRegister = true
            }
        )
        .navigationDestination(isPresented: $showRegister) {
            RegisterView()
        }
    }
}

#Preview {
    NavigationStack {
        LoginView()
    }
}
