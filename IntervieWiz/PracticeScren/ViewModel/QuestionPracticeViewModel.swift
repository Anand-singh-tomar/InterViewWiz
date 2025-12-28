//
//  QuestionPracticeViewModel.swift
//  IntervieWiz
//
//  Created by Anand Singh on 17/12/25.
//

import Foundation
@MainActor
final class QuestionPracticeViewModel: ObservableObject {
    @Published var interview: Interview?
    @Published var questions: [String] = ["empty"]
    @Published var isLoading = false
    @Published var loadingMessage = ""
    @Published var errorMessage = ""
    @Published var remainingTime: String = "00:00"
    private var timer: Timer?
    var timerValue: Int = 0
    private var remainingSeconds: Int = 0
    @Published var evaluation: EvaluationResult?
    @Published var showErrorAlert: Bool = false
    @Published var showErrorTitle: String = ""
    @Published var showErrorMessage: String = ""
    var interviewId: String?
    var userId: String?
    private let service = QuestionApiService()
    
    //    func loadQuestions(
    //        domain: String,
    //        techStack: [String: [String]]
    //    ) async {
    //        isLoading = true
    //        errorMessage = ""
    //
    //        do {
    ////            interview =  Interview(userId: "", domain: domain, technologies: techStack, interViewType:, timeLimit: 30, createdAt: Timer.TimerPublisher.Output.now, Questions: QuestionList1(questions: <#T##String#>, answer: <#T##String#>, feedback: ), isSubmitted: true))
    //            questions = try await service.generateQuestions(
    //                domain: domain,
    //                techStack: techStack
    //            )
    //            isLoading = false
    //        } catch {
    //            errorMessage = "Failed to generate questions"
    //            print(error)
    //        }
    //
    //
    //    }
    
    
    private func settingUpInterView(
        domain: String,
        techStack: [String: [String]],
        prefrences: UserPreferences,
        interViewType: InterviewType
    ) async {

        do {
            let interviewID = try await InterViewRepository.shared.createInterview(
                userId: userId ?? "",
                domain: domain,
                questions: questions,
                timeLimit: prefrences.timeLimit,
                interviewType: interViewType.rawValue,
                techStack: techStack
            )

            guard !interviewID.isEmpty else {
                throw SubmissionError.databaseSaveFailed
            }

            let fetchedInterview = try await InterViewRepository.shared.fetchInterview(
                interviewId: interviewID
            )
            self.interview?.id = interviewID
            self.interview = fetchedInterview
            self.interviewId = interviewID
           print("interview Id ==>",interviewID,interviewId)
        } catch {
            showErrorAlert = true
            showErrorTitle = "Interview Setup Failed"
            showErrorMessage = error.localizedDescription
        }
    }

    
    
    func loadQuestions( domain: String,
                        techStack: [String: [String]],interViewType:InterviewType) async {
        do {
            self.isLoading = true
            self.loadingMessage = "Fetching Prefrences ..."
            let prefrences:UserPreferences  = try await fetchPRefrencesFromDB()
            self.loadingMessage = "Making your Questions ..."
            questions = try await service.generateQuestions1(domain: domain, techStack: techStack, interviewType: interViewType, questionCount: prefrences.questionLimit, difficulty: prefrences.difficulty)
            
            self.loadingMessage = "Setting Your Iterview ..."
            
            await self.settingUpInterView(domain: domain, techStack: techStack, prefrences: prefrences, interViewType: interViewType)
            
            self.loadingMessage = "interview set ..."
            self.isLoading = false
        } catch {
            print(error)
        }
    }
    func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func updateRemainingTimeText() {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        remainingTime = String(format: "%02d:%02d", minutes, seconds)
    }
    func startTimerIfNeeded() {
        startTimer(durationInMinutes: timerValue)
    }

    private func startTimer(durationInMinutes: Int) {
        remainingSeconds = durationInMinutes * 60
        updateRemainingTimeText()

        timer?.invalidate()

        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }

            Task { @MainActor in
                self.remainingSeconds -= 1
                self.updateRemainingTimeText()

                if self.remainingSeconds <= 0 {
                    self.stopTimer()
                    await self.autoSubmitInterview()
                }
            }
        }
    }

    
    
    private func fetchPRefrencesFromDB() async throws ->UserPreferences {
        do {
            let userID = UDHelper.getValue(forKey: "userID") as? String
            self.userId = userID
            let prefrences:UserPreferences  = try await UserRepository.shared.fetchPreferences(userId: userID ?? "" )
            self.timerValue = prefrences.timeLimit
            startTimer(durationInMinutes: prefrences.timeLimit)
            return prefrences
        } catch(let error ) {
            print(error)
            throw error
        }
        
    }
    
    func submitAnswer(
        answer: String,
        question: InterviewQuestion,
        domain: String,
        techStack: [String: [String]],
        index: Int,
        interviewType: InterviewType
    ) async throws -> EvaluationResult {
        self.isLoading = true
        self.loadingMessage = "Evaluating..."
        // 1️⃣ Evaluate
        do {
            let evaluation = try await service.evaluateAnswer(
                question: question.question,
                answer: answer,
                domain: domain,
                techStack: techStack,
                interviewType: interviewType
            )
            print()
            // 2️⃣ Map to local model
            let result = EvaluationResult1(
                score: evaluation.score,
                correctness: evaluation.correctness,
                missingPoints: evaluation.missing_points,
                tone: evaluation.tone,
                relevance: evaluation.relevance,
                improvedAnswer: evaluation.improved_answer
            )
            interview?.questions[index].feedback = result
            // 3️⃣ Save to backend
            let isSaved = try await InterViewRepository.shared.updateAnswer(
                interviewId: interviewId ?? "",
                questionId: question.id,
                answer: answer,
                feedback: result
            )
            interview?.questions[index].answer = answer
            interview?.questions[index].feedback = result
            if !isSaved {
                print("errror occured while update")
                throw SubmissionError.databaseSaveFailed
            }
            
            // 4️⃣ SAVE LOCALLY (IMPORTANT FIX)
            guard var interview = self.interview else { return evaluation }
            DispatchQueue.main.async {
                interview.questions[index].answer = answer
                interview.questions[index].feedback = result
            }
      
            self.isLoading = false
            self.interview = interview
            return evaluation// 🔥 THIS triggers SwiftUI update
        }catch(let error){
            print(error,"  return evaluation")
            throw error
        }
      
    }

    
    


    
    
    func endInterviewManually() async {
        stopTimer()
        await autoSubmitInterview()
    }
    
    
    func endInterView() async {
        
        guard var interview = self.interview else { return }
        
        for index in interview.questions.indices {
            
            let question = interview.questions[index]
            
            // 1️⃣ Block if unanswered
            if question.answer?
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .isEmpty ?? true {
                
                showErrorAlert = true
                showErrorTitle = "Incomplete Interview"
                showErrorMessage = "Please submit your answer for:\n\n\(question.question)"
                return
            }
            
            // 2️⃣ Evaluate only if feedback missing
            if question.feedback == nil {
                do {
                    // 🔥 Evaluate with ChatGPT
                    let evaluation = try await submitAnswer(
                        answer: question.answer ?? "",
                        question: question,
                        domain: interview.domain ?? "",techStack: interview.technologies ?? [:],index:index, interviewType: InterviewType(rawValue: interview.interviewType) ?? .technical
                    )
                    let result = EvaluationResult1(score: evaluation.score, correctness: evaluation.correctness, missingPoints: evaluation.missing_points, tone: evaluation.tone, relevance: evaluation.relevance, improvedAnswer: evaluation.improved_answer)
                    // 🔥 Save to backend
                 let isSaved =   try await InterViewRepository.shared.updateAnswer(
                        interviewId: interview.id ?? "",
                        questionId: question.id,
                        answer: question.answer ?? "",
                        feedback: result
                    )
                    if !isSaved{
                        showErrorAlert = true
                        showErrorTitle = "Failed To Save Answer"
                        showErrorMessage = "Something went Wrong While Saving Answer"
                    }
                    // ✅ SAVE LOCALLY (THIS IS WHAT YOU ASKED)
                    interview.questions[index].feedback = result
                    
                } catch {
                    showErrorAlert = true
                    showErrorTitle = "Evaluation Failed"
                    showErrorMessage = error.localizedDescription
                    return
                }
            }
        }
        
        // 3️⃣ Update state so UI refreshes
        self.interview = interview
    }
      
    
    
    func autoSubmitInterview() async {

        guard let interview else { return }

        isLoading = true
        loadingMessage = "Submitting interview..."

        // 1️⃣ Evaluate what is available
        await endInterView()

        // 2️⃣ Mark submitted
        do {
            try await InterViewRepository.shared.markInterviewSubmitted(
                interviewId: interview.id ?? ""
            )

            self.interview?.isCompleted = true
            stopTimer()

        } catch {
            showErrorAlert = true
            showErrorTitle = "Auto Submit Failed"
            showErrorMessage = error.localizedDescription
        }

        isLoading = false
    }

    
    
}

enum SubmissionError: LocalizedError {
    case databaseSaveFailed

    var errorDescription: String? {
        switch self {
        case .databaseSaveFailed:
            return "Failed to save answer to database."
        }
    }
}
