//
//  HRRoundPracticeScreen.swift
//  IntervieWiz
//
//  Created by Anand Singh on 25/12/25.
//

extension Color {
    static let customBlueGray = Color(
        red: 133.0 / 255.0,
        green: 137.0 / 255.0,
        blue: 159.0 / 255.0
    )
    static let customBlue = Color(
        red: 45.0 / 255.0,
        green: 61.0 / 255.0,
        blue: 110.0 / 255.0
    )
    static let screenBackground = Color(
        red: 244.0 / 255.0,
        green: 244.0 / 255.0,
        blue: 255.0 / 255.0
    )
}



import SwiftUI
enum InterviewType:String, Identifiable,Equatable {
    case communication
    case confidence
    case randomQA
    case technical
    case behavioural
    var id: String { rawValue }
    var title: String {
        switch self {
        case .communication: return "Communication Skills"
        case .confidence: return "Confidence Booster"
        case .randomQA: return "Random Q&A"
        case .technical:
            return ""
        case .behavioural:
            return ""
        }
    }

    var subtitle: String {
        switch self {
        case .communication: return "Improve clarity & fluency"
        case .confidence: return "Practice positive speaking habits"
        case .randomQA: return "Get instant interview questions"
        case .technical:
            return ""
        case .behavioural:
            return ""
        }
    }

    var icon: String {
        switch self {
        case .communication: return "bubble.left.fill"
        case .confidence: return "face.smiling.fill"
        case .randomQA: return "questionmark.circle.fill"
        case .technical:
            return ""
        case .behavioural:
            return ""
        }
    }

    var color: Color {
        switch self {
        case .communication: return .purple
        case .confidence: return .green
        case .randomQA: return .orange
        case .technical:
            return .orange
        case .behavioural:
            return .orange
        }
    }

    var cardTitle: String {
        switch self {
        case .communication:
            return "Practice explaining your ideas clearly and precisely"
        case .confidence:
            return "Improve confidence, tone, and positive expression"
        case .randomQA:
            return "Answer spontaneous interview questions"
        case .technical:
            return ""
        case .behavioural:
            return ""
        }
    }

    var cardImage: String {
        switch self {
        case .communication: return "icon3"
        case .confidence: return "icon2"
        case .randomQA: return "icon1"
        case .technical:
            return ""
        case .behavioural:
            return ""
        }
    }
}

struct HRRoundPracticeScreen: View {

    let type: InterviewType
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: 0) {

            // MARK: - Header
            HStack(spacing: 12) {

                Image(systemName: type.icon)
                    .resizable()
                    .frame(width: 36, height: 36)
                    .foregroundColor(type.color)

                VStack(alignment: .leading, spacing: 4) {
                    Text(type.title)
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundColor(.customBlue)

                    Text(type.subtitle)
                        .font(.system(size: 16))
                        .foregroundColor(.customBlueGray)
                }

                Spacer()
            }
            .padding(.top, 24)
            .padding(.horizontal, 16)

            // MARK: - Card Content
            VStack(spacing: 0) {

                Image(type.cardImage)
                    .resizable()
                    .scaledToFit()
                    .frame(height: 220)
                    .padding(.horizontal, 24)
                    .padding(.top, 24)

                Text(type.cardTitle)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.customBlueGray)
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    .padding(.bottom, 32)

                Divider()
                    .padding(.horizontal, 24)

                Button(action: onStart) {
                    Text("Start Practice")
                        .fontWeight(.medium)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(type.color)
                        .cornerRadius(24)
                }
                .padding(16)
            }
            .background(Color.white)
            .cornerRadius(20)
            .padding(.top, 40)
            .padding(.horizontal, 16)

            Spacer()
        }
        .background(Color.screenBackground.ignoresSafeArea())
    }
}


#Preview {
    HRRoundPracticeScreen(type: .communication, onStart: {
    })
}
