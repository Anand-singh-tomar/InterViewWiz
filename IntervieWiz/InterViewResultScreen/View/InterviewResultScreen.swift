//
//  InterviewResultScreen.swift
//  IntervieWiz
//
//  Created by Anand Singh on 27/12/25.
//

import SwiftUI

import SwiftUI

struct InterviewResultScreen: View {

    let score: Double
    let correctness: String
    let missingPoints: String
    let feedback: String
    let timeTaken: String
    let totalQuestions: Int
    let answeredQuestions: Int

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {

            // MARK: - Background
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.15, blue: 0.30),
                    Color(red: 0.04, green: 0.10, blue: 0.20)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {

                    // MARK: - Header
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .resizable()
                            .frame(width: 80, height: 80)
                            .foregroundColor(.green)

                        Text("Interview Completed!")
                            .font(.title.bold())
                            .foregroundColor(.white)

                        HStack(spacing: 6) {
                            Text("Your Score:")
                                .foregroundColor(.white.opacity(0.8))
                            Text("\(String(format: "%.1f", score)) / 10")
                                .font(.title2.bold())
                                .foregroundColor(.orange)
                        }
                    }
                    .padding(.top, 32)

                    // MARK: - Feedback Cards
                    VStack(spacing: 14) {

                        ResultInfoCard(
                            icon: "checkmark.seal.fill",
                            title: "Correctness",
                            value: correctness,
                            color: .green
                        )

                        ResultInfoCard(
                            icon: "exclamationmark.triangle.fill",
                            title: "Missing Points",
                            value: missingPoints,
                            color: .yellow
                        )

                        ResultInfoCard(
                            icon: "text.bubble.fill",
                            title: "Feedback",
                            value: feedback,
                            color: .blue
                        )
                    }
                    .padding(.horizontal)

                    // MARK: - Stats
                    HStack(spacing: 16) {

                        StatCard(
                            icon: "timer",
                            title: "Time Taken",
                            value: timeTaken
                        )

                        StatCard(
                            icon: "checkmark.square.fill",
                            title: "Questions",
                            value: "\(answeredQuestions) / \(totalQuestions)"
                        )
                    }
                    .padding(.horizontal)

                    // MARK: - CTA Button
                    Button {
                        dismiss()
                    } label: {
                        Text("View Detailed Report")
                            .font(.headline)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.green)
                            .cornerRadius(16)
                    }
                    .padding(.horizontal)
                    .padding(.top, 16)
                }
                .padding(.bottom, 32)
            }
        }
        .navigationBarBackButtonHidden(true) // blocks swipe & back button
    }
}
struct ResultInfoCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(value)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(18)
        .shadow(radius: 4)
    }
}
struct StatCard: View {
    let icon: String
    let title: String
    let value: String

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.white)

            Text(title)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))

            Text(value)
                .font(.headline.bold())
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.15))
        .cornerRadius(18)
    }
}


#Preview {
    InterviewResultScreen(
            score: 8.5,
            correctness: "Good understanding of concepts Good understanding of conceptsGood understanding of conceptsGood understanding of conceptsGood understanding of conceptsGood understanding of conceptsGood understanding of conceptsGood understanding of concepts",
            missingPoints: "Could mention design patterns",
            feedback: "Clear answers with good structure",
            timeTaken: "12 min 45 sec",
            totalQuestions: 8,
            answeredQuestions: 8
        )
}
