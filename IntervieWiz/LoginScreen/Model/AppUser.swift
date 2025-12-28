//
//  AppUser.swift
//  IntervieWiz
//
//  Created by Anand Singh on 22/12/25.
//

import Foundation
import FirebaseFirestore

struct AppUser: Identifiable, Codable {

    @DocumentID var id: String?

    let name: String
    let email: String
    let photoUrl: String?

    let createdAt: Timestamp
    let lastActiveAt: Timestamp
    let userID:String

    let preferences: UserPreferences
    let stats: UserStats?
}


struct UserPreferences: Codable {

    let focusAreas: [String]   // Technical, Communication, Confidence
    let questionLimit: Int
    let difficulty: String
    let timeLimit: Int
}

enum DifficultyLevel: String, Codable ,CaseIterable{
    case easy
    case medium
    case hard
}
struct UserStats: Codable {
    let totalInterviews: Int
    let totalQuestions: Int
    let averageScore: Double
}
