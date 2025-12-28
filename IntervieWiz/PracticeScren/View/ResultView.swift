//
//  ResultView.swift
//  IntervieWiz
//
//  Created by Anand Singh on 19/12/25.
//

import SwiftUI

import SwiftUI

struct ResultView: View {

    let evaluation: EvaluationResult1
//    var onRetry: () -> Void
//    var onNext: () -> Void
    @Binding var path: NavigationPath
    @State private var showImprovedAnswer = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {

                // MARK: - SCORE CARD
                HStack(spacing: 12) {
                    Text("Your Score")
                        .font(.headline)
Spacer()
                    ZStack {
                        Circle()
                            .stroke(Color.green.opacity(0.2), lineWidth: 14)

                        Circle()
                            .trim(from: 0, to: CGFloat(evaluation.score) / 10)
                            .stroke(Color.green, style: StrokeStyle(lineWidth: 14, lineCap: .round))
                            .rotationEffect(.degrees(-90))

                        Text("\(evaluation.score)/10")
                            .font(.largeTitle.bold())
                    }
                    .frame(width: 100, height: 100)
                }
                .frame(maxWidth: .infinity,alignment: .leading)
                .padding()
                .background(Color.white)
                .cornerRadius(20)
                .shadow(radius: 6)

                // MARK: - FEEDBACK SECTIONS
                feedbackCard(
                    title: "Correctness",
                    icon: "checkmark.seal.fill",
                    color: .green,
                    text: evaluation.correctness
                )

                feedbackCard(
                    title: "Missing Points",
                    icon: "exclamationmark.triangle.fill",
                    color: .orange,
                    text: evaluation.missingPoints
                )

                feedbackCard(
                    title: "Tone",
                    icon: "waveform",
                    color: .blue,
                    text: evaluation.tone
                )

                feedbackCard(
                    title: "Relevance",
                    icon: "target",
                    color: .purple,
                    text: evaluation.relevance
                )

                // MARK: - IMPROVED ANSWER
                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Label("Improved Answer", systemImage: "sparkles")
                            .font(.headline)

                        Spacer()

                        Button {
                            withAnimation {
                                showImprovedAnswer.toggle()
                            }
                        } label: {
                            Image(systemName: showImprovedAnswer ? "chevron.up" : "chevron.down")
                        }
                    }

                    if showImprovedAnswer {
                        Text(evaluation.improvedAnswer)
                            .padding()
                            .background(Color(.secondarySystemBackground))
                            .cornerRadius(14)
                            .transition(.opacity)
                    }
                }
                .padding()
                .background(Color.white)
                .cornerRadius(20)
                .shadow(radius: 6)

                // MARK: - ACTION BUTTONS
                HStack(spacing: 16) {

//                    Button(action: onRetry) {
//                        Label("Retry", systemImage: "arrow.counterclockwise")
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                            .background(Color.orange)
//                            .foregroundColor(.white)
//                            .cornerRadius(16)
//                    }

//                    Button(action: onNext) {
//                        Label("Next", systemImage: "arrow.right")
//                            .frame(maxWidth: .infinity)
//                            .padding()
//                            .background(Color.blue)
//                            .foregroundColor(.white)
//                            .cornerRadius(16)
//                    }
                }
                .padding(.bottom, 30)
            }
            .padding()
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Result")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - REUSABLE CARD
    private func feedbackCard(
        title: String,
        icon: String,
        color: Color,
        text: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon)
                .font(.headline)
                .foregroundColor(color)
                .frame(alignment: .leading)

            Text(text)
                .font(.body)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity,alignment: .leading)
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .shadow(radius: 6)
    }
}


#Preview {
    ResultView(
           evaluation: EvaluationResult1(
               score: 3,
               correctness: "Basic understanding shown but lacks clarity.",
               missingPoints: "Explain MVVM roles, SwiftUI bindings, ObservableObject.",
               tone: "Informal and unclear.",
               relevance: "Relevant but shallow.",
               improvedAnswer: "MVVM separates View, Model, and ViewModel..."
           ),
//           onNext: {}
            path: .constant(NavigationPath())
       )
}
