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
    private(set) var isSubmittingRating = false

    private(set) var studySession: StudySessionResponse?
    private(set) var currentWordIndex = 0
    private(set) var isSessionCompleted = false

    var errorMessage: String?
    var startStudyErrorMessage: String?
    var ratingErrorMessage: String?

    init(repository: VocabularyRepository = VocabularyRepository()) {
        self.repository = repository
    }

    var currentWord: StudySessionWord? {
        guard let studySession else {
            return nil
        }

        guard studySession.words.indices.contains(currentWordIndex) else {
            return nil
        }

        return studySession.words[currentWordIndex]
    }

    var totalSessionWords: Int {
        studySession?.totalWords ?? 0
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
        ratingErrorMessage = nil
        studySession = nil
        currentWordIndex = 0
        isSessionCompleted = false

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

    @discardableResult
    func submitCurrentWordRating(_ rating: String) async -> Bool {
        guard !isSubmittingRating else {
            return false
        }

        guard
            let sessionID = studySession?.sessionID,
            let word = currentWord
        else {
            ratingErrorMessage = "Unable to find the current study word."
            return false
        }

        isSubmittingRating = true
        ratingErrorMessage = nil

        defer {
            isSubmittingRating = false
        }

        do {
            let response = try await repository.submitWordRating(
                sessionID: sessionID,
                wordID: word.wordID,
                rating: rating
            )

            if response.status == "completed"
                || response.remainingWords == 0 {
                isSessionCompleted = true
            } else {
                currentWordIndex += 1

                guard currentWord != nil else {
                    ratingErrorMessage = "Unable to load the next word."
                    return false
                }
            }

            return true

        } catch {
            ratingErrorMessage = error.localizedDescription
            return false
        }
    }
}
