//
//  Untitled.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 15/12/26.
//

import Foundation
import Observation

@MainActor
@Observable
final class VocabularyViewModel {
    private let repository: VocabularyRepository

    private(set) var learnedWordsCount = 0
    private(set) var isLoading = true

    private(set) var isStartingStudy = false
    private(set) var studySession: StudySessionResponse?

    var errorMessage: String?
    var startStudyErrorMessage: String?

    init(repository: VocabularyRepository = VocabularyRepository()) {
        self.repository = repository
    }

    func loadLearnedWordsCount() async {
        isLoading = true
        errorMessage = nil

        do {
            learnedWordsCount = try await repository.fetchLearnedWordsCount()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    @discardableResult
    func startStudySession() async -> Bool {
        guard !isStartingStudy else {
            return false
        }

        isStartingStudy = true
        startStudyErrorMessage = nil
        studySession = nil

        defer {
            isStartingStudy = false
        }

        do {
            let response = try await repository.startStudySession()

            guard response.status == "in_progress" else {
                startStudyErrorMessage = "No vocabulary words are available yet."
                return false
            }

            guard
                let sessionID = response.sessionID,
                !sessionID.isEmpty,
                !response.words.isEmpty
            else {
                startStudyErrorMessage = "Unable to load your study session."
                return false
            }

            studySession = response
            return true

        } catch {
            startStudyErrorMessage = error.localizedDescription
            return false
        }
    }
}
