//
//  VocabularyRepository.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 15/12/26.
//

import Foundation
import Supabase

struct LearnedWordRecord: Decodable {
    let wordID: Int64

    enum CodingKeys: String, CodingKey {
        case wordID = "word_id"
    }
}

final class VocabularyRepository {
    private let client: SupabaseClient

    init(client: SupabaseClient = SupabaseClientProvider.shared) {
        self.client = client
    }

    func fetchLearnedWordsCount() async throws -> Int {
        let records: [LearnedWordRecord] = try await client
            .from("user_word_progress")
            .select("word_id")
            .execute()
            .value

        return records.count
    }

    func startStudySession() async throws -> StudySessionResponse {
        let response: StudySessionResponse = try await client
            .rpc("start_study_session")
            .execute()
            .value

        return response
    }

    func submitWordRating(
        sessionID: String,
        wordID: Int64,
        rating: String
    ) async throws -> SubmitWordRatingResponse {
        let params = SubmitWordRatingParams(
            p_session_id: sessionID,
            p_word_id: wordID,
            p_rating: rating,
            p_timezone: TimeZone.current.identifier
        )

        let response: SubmitWordRatingResponse = try await client
            .rpc("submit_word_rating", params: params)
            .execute()
            .value

        return response
    }
}
