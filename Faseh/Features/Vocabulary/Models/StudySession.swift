//
//  StudySession.swift
//  Faseh
//
//  Created by Ahmad Zuhal Zhafran on 18/12/26.
//

import Foundation

struct StudySessionResponse: Decodable {
    let status: String
    let sessionID: String?
    let startedAt: String?
    let totalWords: Int?
    let completedWords: Int?
    let remainingWords: Int?
    let words: [StudySessionWord]

    enum CodingKeys: String, CodingKey {
        case status
        case sessionID = "session_id"
        case startedAt = "started_at"
        case totalWords = "total_words"
        case completedWords = "completed_words"
        case remainingWords = "remaining_words"
        case words
    }
}

struct StudySessionWord: Decodable, Identifiable {
    let wordID: Int64
    let word: String
    let meaning: String
    let partOfSpeech: String
    let exampleSentence: String
    let exampleTranslation: String
    let wordType: String
    let status: String
    let position: Int

    var id: Int64 {
        wordID
    }

    enum CodingKeys: String, CodingKey {
        case wordID = "word_id"
        case word
        case meaning
        case partOfSpeech = "part_of_speech"
        case exampleSentence = "example_sentence"
        case exampleTranslation = "example_translation"
        case wordType = "word_type"
        case status
        case position
    }
}

struct SubmitWordRatingParams: Encodable {
    let p_session_id: String
    let p_word_id: Int64
    let p_rating: String
    let p_timezone: String
}

struct SubmitWordRatingResponse: Decodable {
    let status: String
    let remainingWords: Int?

    enum CodingKeys: String, CodingKey {
        case status
        case remainingWords = "remaining_words"
    }
}
