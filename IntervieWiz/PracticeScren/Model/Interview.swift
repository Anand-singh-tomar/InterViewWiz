//
//  Interview.swift
//  IntervieWiz
//
//  Created by Anand Singh on 22/12/25.
//

import Foundation
struct Interview: Identifiable, Codable {

    var id: String?   // @DocumentID

    let userId: String
    let domain: String
    let technologies: [String: [String]]
    let interviewType: String
    let timeLimit: Int

    let createdAt: Date
    var questions: [InterviewQuestion]
    var isCompleted: Bool
}


struct InterviewQuestion: Identifiable, Codable {

    var id: String   // IMPORTANT: manual ID for array updates

    let question: String
    var answer: String?
    var feedback: EvaluationResult1?
    var isSubmitted: Bool
}

