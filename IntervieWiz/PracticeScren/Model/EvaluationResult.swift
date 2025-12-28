//
//  EvaluationResult.swift
//  IntervieWiz
//
//  Created by Anand Singh on 17/12/25.
//

import Foundation

//struct EvaluationResult: Codable {
//    let score: Int
//    let correctness: String
//    let missing_points: String
//    let tone: String
//    let relevance: String
//    let improved_answer: String
//}

//confidence questionlimit


enum EvaluationCriteria: String, CaseIterable, Codable {
    case technicalAccuracy = "Technical Accuracy"
    case communication = "Communication"
    case confidence = "Confidence"
    case clarity = "Clarity"
    case depth = "Depth"
    case structure = "Structure"
    case leadership = "Leadership"
    case relevance = "Relevance"
}
