//
//  AuthViewModel.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 15/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class AuthViewModel {
    private let repository: AuthRepository

    private(set) var isLoading = true
    private(set) var isAuthenticated = false

    var errorMessage: String?
    var successMessage: String?

    init(repository: AuthRepository = AuthRepository()) {
        self.repository = repository

        Task {
            await restoreSession()
        }
    }

    func restoreSession() async {
        isLoading = true

        do {
            try await repository.restoreSession()
            isAuthenticated = true
        } catch {
            isAuthenticated = false
        }

        isLoading = false
    }

    func signIn(email: String, password: String) async {
        guard validate(email: email, password: password) else {
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            try await repository.signIn(
                email: email,
                password: password
            )

            isAuthenticated = true
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func signUp(
        email: String,
        password: String,
        confirmPassword: String
    ) async {
        guard validate(email: email, password: password) else {
            return
        }

        guard password == confirmPassword else {
            errorMessage = "Passwords do not match."
            return
        }

        isLoading = true
        errorMessage = nil
        successMessage = nil

        do {
            let hasSession = try await repository.signUp(
                email: email,
                password: password
            )

            if hasSession {
                isAuthenticated = true
            } else {
                successMessage = """
                Account created successfully.
                Please check your email to confirm your account.
                """
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func signOut() async {
        isLoading = true
        errorMessage = nil

        do {
            try await repository.signOut()
            isAuthenticated = false
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    private func validate(email: String, password: String) -> Bool {
        guard !email.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            errorMessage = "Please enter your email address."
            return false
        }

        guard email.contains("@"), email.contains(".") else {
            errorMessage = "Please enter a valid email address."
            return false
        }

        guard !password.isEmpty else {
            errorMessage = "Please enter your password."
            return false
        }

        return true
    }
}
