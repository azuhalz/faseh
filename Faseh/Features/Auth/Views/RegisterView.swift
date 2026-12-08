//
//  RegisterView.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 08/12/26.
//

import SwiftUI

struct RegisterView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        AuthLandingView(
            title: "Create Account",
            subtitle: "Start your English learning\njourney today",
            emailButtonTitle: "Sign Up with Email",
            footerText: "Already have an account?",
            footerActionTitle: "Sign In",
            onGoogleTap: {
                // Google Sign-In will be implemented later.
            },
            onEmailTap: {
                // Email registration screen will be implemented later.
            },
            onFooterTap: {
                dismiss()
            }
        )
        .navigationBarBackButtonHidden()
    }
}

#Preview {
    NavigationStack {
        RegisterView()
    }
}

