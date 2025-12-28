//
//  PracticeModule.swift
//  IntervieWiz
//
//  Created by Anand Singh on 25/12/25.
//

import Foundation
import SwiftUICore
enum PracticeModule: Identifiable, CaseIterable {
    case communication
    case confidence
    case randomQA

    var id: String { title }

    var title: String {
        switch self {
        case .communication: return "Communication Skills"
        case .confidence: return "Confidence Booster"
        case .randomQA: return "Random Q&A"
        }
    }

    var subtitle: String {
        switch self {
        case .communication: return "Improve clarity & fluency"
        case .confidence: return "Practice positive speaking habits"
        case .randomQA: return "Get instant interview questions"
        }
    }

    var icon: String {
        switch self {
        case .communication: return "message.fill"
        case .confidence: return "face.smiling.fill"
        case .randomQA: return "questionmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .communication: return .purple
        case .confidence: return .green
        case .randomQA: return .orange
        }
    }
}
