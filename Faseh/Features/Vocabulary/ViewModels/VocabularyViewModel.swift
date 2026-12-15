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

    var errorMessage: String?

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
}
