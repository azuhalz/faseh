//
//  LoginView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 08/12/26.
//

import SwiftUI

struct LoginView: View {
    @State private var showRegister = false

    var body: some View {
        AuthLandingView(
            title: "Welcome Back",
            subtitle: "Sign in to continue your\nEnglish learning journey",
            emailButtonTitle: "Sign In with Email",
            footerText: "Don't have an account?",
            footerActionTitle: "Sign Up",
            onGoogleTap: {
                // Google Sign-In will be implemented later.
            },
            onEmailTap: {
                // Email login screen will be implemented later.
            },
            onFooterTap: {
                showRegister = true
            }
        )
        .navigationBarBackButtonHidden()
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
