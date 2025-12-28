//
//  Feedback.swift
//  IntervieWiz
//
//  Created by Anand Singh on 22/12/25.
//

import Foundation
struct Feedback: Identifiable, Codable {

  var id: String?   //   @DocumentID

    let userId: String
    let interviewId: String

    let question: String
    let answer: String

    let time: TimeInfo
    let evaluation: EvaluationResult1
    let focusScores: FocusScores

    let createdAt:String
}


struct TimeInfo: Codable {
    let timeLimit: Int       // seconds
    let timeTaken: Int       // seconds
    let exceeded: Bool
}

struct EvaluationResult1: Codable, Equatable, Hashable {

    let score: Int
    let correctness: String

    let missingPoints: String
    let tone: String
    let relevance: String

    let improvedAnswer: String

    enum CodingKeys: String, CodingKey {
        case score
        case correctness
        case missingPoints = "missingPoints"
        case tone
        case relevance
        case improvedAnswer = "improvedAnswer"
    }
}

struct FocusScores: Codable {

    let technical: Int
    let communication: Int
    let confidence: Int
    let clarity: Int
}
