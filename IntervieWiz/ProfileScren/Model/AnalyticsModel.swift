//
//  AnalyticsModel.swift
//  IntervieWiz
//
//  Created by Anand Singh on 19/12/25.
//

import Foundation
struct AnalyticsModel: Codable {
    let avgScore: Double
    let technicalAvg: Double
    let communicationAvg: Double
    let clarityAvg: Double
    let confidenceAvg: Double
    let problemSolvingAvg: Double
    let totalSessions: Int
    let totalQuestions: Int
}
