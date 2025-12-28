//
//  VoicePracticeScreen.swift
//  IntervieWiz
//
//  Created by Anand Singh on 16/11/25.
//

import SwiftUI

struct qustionPracticeScreen: View {
    
    // MARK: - Inputs
    var questions: [String]?
    @Binding var path: NavigationPath
    var domain: String?
    var selectedTech: [String: [String]]?
    var interViewType: InterviewType
    
    // MARK: - State
    @State private var index = 0
    @State private var showFullQuestion = false
    @State private var showFullAnswer = false
    @State private var isUserTapBack = false
    @State private var showEndInterviewAlert = false
    
    @StateObject private var speech = SpeechRecognizer()
    @StateObject private var viewModel = QuestionPracticeViewModel()
    
    // MARK: - BODY
    var body: some View {
        ZStack {
            VStack(spacing: 16) {
                
                questionCard
                answerCard
                
                Spacer()
                
                footerControls
            }
            
            if viewModel.isLoading {
                loadingOverlay
            }
        }
        .navigationTitle("Practice Mode")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            
                navigationToolbar
                rightButton
            
        }
        .sheet(isPresented: $showFullQuestion) {
            FullScreenTextView(
                title: currentQuestion,
                isEditable: false,
                text: answerBinding
            )
        }
        .sheet(isPresented: $showFullAnswer) {
            FullScreenTextView(
                title: "Your Answer",
                isEditable: true,
                text: answerBinding
            )
        }
        .alert(viewModel.showErrorTitle, isPresented: $viewModel.showErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(viewModel.showErrorMessage)
        }
        .alert("Exit Interview?", isPresented: $isUserTapBack) {
            Button("Cancel", role: .cancel) { }
            Button("Exit", role: .destructive) {
                path.removeLast()
            }
        } message: {
            Text("You are leaving the interview. Progress may be lost.")
        }
        .task {
            if viewModel.questions.count == 1 {
                await viewModel.loadQuestions(
                    domain: domain ?? "",
                    techStack: selectedTech ?? [:],
                    interViewType: interViewType
                )
            }
        }
    }
    
    // MARK: - QUESTION CARD
    private var questionCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            HStack {
                Text("Question \(index + 1)/\(viewModel.questions.count)")
                    .foregroundColor(.gray)
                
                Spacer()
                
                Button {
                    showFullQuestion = true
                } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                }
            }
            
            Text(currentQuestion)
                .font(.title3.bold())
                .padding()
                .background(Color(.secondarySystemBackground))
                .cornerRadius(16)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .padding(.horizontal)
    }
    
    // MARK: - ANSWER CARD
    private var answerCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            
            HStack {
                Text("Your Answer")
                    .font(.headline)
                
                Spacer()
                
                Button {
                    showFullAnswer = true
                } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                }
            }
            
            TextEditor(text: answerBinding)
                .frame(height: 300)
                .padding(10)
                .background(Color(.secondarySystemBackground))
                .cornerRadius(16)
                .onChange(of: speech.transcribedText) { newValue in
                    if speech.isRecording {
                        viewModel.interview?.questions[index].answer = newValue
                    }
                }
            
            questionNavigation
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .padding(.horizontal)
    }
    
    // MARK: - QUESTION NAVIGATION
    private var questionNavigation: some View {
        HStack {
            Button {
                goToPreviousQuestion()
            } label: {
                Image(systemName: "arrow.left.circle.fill")
                    .font(.title2)
            }
            .disabled(index == 0)
            
            Spacer()
            
            Button {
                goToNextQuestion()
            } label: {
                Image(systemName: "arrow.right.circle.fill")
                    .font(.title2)
            }
            .disabled(index >= viewModel.questions.count - 1)
        }
    }
    
    // MARK: - FOOTER CONTROLS
    private var footerControls: some View {
        HStack(spacing: 20) {
            
            Button {
                speech.startRecording()
            } label: {
                Image(systemName: "mic.fill")
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .clipShape(Circle())
            }
            .disabled(speech.isRecording)
            
            Button {
                speech.stopRecording()
            } label: {
                Image(systemName: "stop.fill")
                    .padding()
                    .background(Color.red)
                    .foregroundColor(.white)
                    .clipShape(Circle())
            }
            .disabled(!speech.isRecording)
            
            Button {
                submitAnswer()
            } label: {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title)
                    .foregroundColor(.green)
            }
            
            Button {
                path.append(
                    AppRoute.ResultView(
                        EvaluationResult: viewModel.interview?.questions[index].feedback
                        ?? EvaluationResult1(score: 0, correctness: "", missingPoints: "", tone: "", relevance: "", improvedAnswer: "")
                    )
                )
            } label: {
                Text("See Result")
                    .font(.system(size: 18))
            }
            
        }
        .padding(.bottom)
    }
    
    // MARK: - LOADING OVERLAY
    private var loadingOverlay: some View {
        VStack(spacing: 16) {
            ProgressView()
                .scaleEffect(1.4)
            
            Text(viewModel.loadingMessage)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(0.15))
    }
    
    // MARK: - BACK BUTTON
    private var navigationToolbar: some ToolbarContent {
        
        // LEFT SIDE — BACK
        ToolbarItem(placement: .navigationBarLeading) {
            Button {
                isUserTapBack = true
            } label: {
                HStack {
                    Image(systemName: "chevron.left")
                    Text("Back")
                }
            }
        }
        
    }
    private var rightButton: some ToolbarContent {
        
        // LEFT SIDE — BACK
        // RIGHT SIDE — TIMER + ENDkl;
        ToolbarItem(placement: .navigationBarTrailing) {
            HStack(spacing: 12) {
                
                // ⏱ TIMER
                Text("⏱ \(viewModel.remainingTime)")
                    .font(.footnote.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.blue.opacity(0.1))
                    .cornerRadius(12)
                
                // ⛔ END INTERVIEW
                Button {
                    showEndInterviewAlert = true
                    Task{
                        await viewModel.endInterView()
                    }
                } label: {
                    Image(systemName: "stop.circle.fill")
                        .foregroundColor(.red)
                        .font(.title3)
                }
            }
        }
        
    }
    
    
    
    // MARK: - HELPERS
    
    private var currentQuestion: String {
        viewModel.questions.indices.contains(index)
        ? viewModel.questions[index]
        : ""
    }
    
    private var answerBinding: Binding<String> {
        Binding(
            get: {
                viewModel.interview?.questions[index].answer ?? ""
            },
            set: { newValue in
                viewModel.interview?.questions[index].answer = newValue
            }
        )
    }
    
    // MARK: - ACTIONS
    
    private func submitAnswer() {
        speech.stopRecording()
        
        Task {
            do {
                guard let question = viewModel.interview?.questions[index] else { return }
                
                _ = try await viewModel.submitAnswer(
                    answer: question.answer ?? "",
                    question: question,
                    domain: domain ?? "",
                    techStack: selectedTech ?? [:],
                    index: index,
                    interviewType: interViewType
                )
            } catch {
                print(error)
            }
        }
    }
    
    private func goToNextQuestion() {
        if index < viewModel.questions.count - 1 {
            index += 1
        }
    }
    
    private func goToPreviousQuestion() {
        if index > 0 {
            index -= 1
        }
    }
}

// ------------------ PREVIEW ------------------
#Preview {
    qustionPracticeScreen(
        questions: ["Explain the concept of concurrency in iOS and how you handle it in your projects."],
        path: .constant(NavigationPath()), interViewType: .technical
    )
}
