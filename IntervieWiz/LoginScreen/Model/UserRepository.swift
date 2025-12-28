//
//  UserRepository.swift
//  IntervieWiz
//
//  Created by Anand Singh on 22/12/25.
//

import Foundation
import FirebaseFirestoreInternal
import FirebaseFirestore

final class UserRepository {

    static let shared = UserRepository()
    private let db = Firestore.firestore()

    private init() {}

    func createUserIfNeeded(
        uid: String,
        name: String,
        email: String,
        photoUrl: String?
    ) async throws {
     print(uid,"<===uid")
        let ref = db.collection("users").document(uid)
        let snapshot = try await ref.getDocument()

        
        if snapshot.exists {
            try await ref.updateData([
                "lastActiveAt": Timestamp()
            ])
            return
        }

        
        let user = AppUser(
            id: nil, // NEVER set @DocumentID manually
            name: name,
            email: email,
            photoUrl: photoUrl,
            createdAt: Timestamp(),
            lastActiveAt: Timestamp(),
            userID: uid,
            preferences: UserPreferences(
                focusAreas: ["Technical"],
                questionLimit: 10,
                difficulty: "easy",
                timeLimit: 30
            ),
            stats: UserStats(
                totalInterviews: 0,
                totalQuestions: 0,
                averageScore: 0,
//                lastPracticeDate: nil
            )
        )

        try ref.setData(from: user)
    }
    
    
    func savePreferences(
          userId: String,
          preferences: UserPreferences
      ) async throws {

          let ref = db.collection("users").document(userId)

          try await ref.updateData([
              "preferences": [
                  "focusAreas": preferences.focusAreas,
                  "questionLimit": preferences.questionLimit,
                  "difficulty": preferences.difficulty,
                  "timeLimit": preferences.timeLimit
              ],
              "updatedAt": FieldValue.serverTimestamp()
          ])
      }
    
    func fetchPreferences(userId: String) async throws -> UserPreferences {
         let ref = db.collection("users").document(userId)

         let snapshot = try await ref.getDocument()

         guard
             let data = snapshot.data(),
             let prefData = data["preferences"] as? [String: Any],
             let focusAreas = prefData["focusAreas"] as? [String],
             let questionLimit = prefData["questionLimit"] as? Int,
             let difficultyRaw = prefData["difficulty"] as? String,
             let difficulty = DifficultyLevel(rawValue: difficultyRaw),
             let timeLimit = prefData["timeLimit"] as? Int
         else {
             throw NSError(
                 domain: "FirestoreError",
                 code: -1,
                 userInfo: [NSLocalizedDescriptionKey: "Invalid or missing preferences data"]
             )
         }

         return UserPreferences(
             focusAreas: focusAreas,
             questionLimit: questionLimit,
             difficulty: difficulty.rawValue,
             timeLimit: timeLimit
         )
     }
}

