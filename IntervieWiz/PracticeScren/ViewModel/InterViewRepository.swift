//
//  InterViewRepository.swift
//  IntervieWiz
//
//  Created by Anand Singh on 27/12/25.
//

import Foundation
import FirebaseFirestoreInternal
final class InterViewRepository {
   static let shared = InterViewRepository()
    private init() {}
    
    func markInterviewSubmitted(interviewId: String) async throws -> Bool {

        let docRef = Firestore.firestore()
            .collection("interviews")
            .document(interviewId)

        do {
            try await docRef.updateData([
                "isSubmitted": true,
                "submittedAt": Date.self
            ])
            return true
        } catch {
            throw error
        }
    }

  
    func createInterview(
        userId: String,
        domain: String,
        questions: [String],
        timeLimit: Int,
        interviewType: String,
        techStack: [String: [String]]
    ) async throws -> String {

        let interviewQuestions = questions.map {
            InterviewQuestion(
                id: UUID().uuidString,
                question: $0,
                answer: nil,
                feedback: nil,
                isSubmitted: false
            )
        }

        let interview = Interview(
            id: nil, // 🔑 Firestore will assign
            userId: userId,
            domain: domain,
            technologies: techStack,
            interviewType: interviewType,
            timeLimit: timeLimit,
            createdAt: Date(),
            questions: interviewQuestions, isCompleted: false
        )

        let ref = Firestore.firestore()
            .collection("interviews")
            .document() // auto ID

        try ref.setData(from: interview)

        // ✅ RETURN interviewId
        print(ref.documentID)
        return ref.documentID
    }

    func fetchInterview(interviewId: String) async throws -> Interview {
        let ref = Firestore.firestore()
            .collection("interviews")
            .document(interviewId)

        return try await ref.getDocument(as: Interview.self)
    }
    
    
    func updateAnswer(
        interviewId: String,
        questionId: String,
        answer: String,
        feedback: EvaluationResult1
    ) async throws -> Bool {

        let ref = Firestore.firestore()
            .collection("interviews")
            .document(interviewId)

        let snapshot = try await ref.getDocument()

        guard var interview = try? snapshot.data(as: Interview.self) else {
            print("❌ Failed to decode interview")
            return false
        }

        guard let index = interview.questions.firstIndex(where: { $0.id == questionId }) else {
            print("❌ Question ID not found:", questionId)
            return false
        }

        interview.questions[index].answer = answer
        interview.questions[index].feedback = feedback
        interview.questions[index].isSubmitted = true

        // 🔥 Use setData + merge
        try await ref.setData(
            ["questions": try Firestore.Encoder().encode(interview.questions)],
            merge: true
        )

        print("✅ Answer saved to Firestore")
        return true
    }


    
}
