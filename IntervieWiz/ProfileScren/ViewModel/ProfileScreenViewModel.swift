//
//  ProfileScreenViewModel.swift
//  IntervieWiz
//
//  Created by Anand Singh on 18/12/25.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

@MainActor
final class ProfileViewModel: ObservableObject {

    @Published var user: AppUser?
    @Published var analytics: AnalyticsModel?

    private let db = Firestore.firestore()

    func loadProfile() {
        let userID = UDHelper.getValue(forKey: "userID") as? String

        db.collection("users")
            .document(userID ?? "")
            .getDocument { snapshot, error in

                if let error = error {
                    print("❌ Firestore error:", error.localizedDescription)
                    return
                }

                guard let snapshot = snapshot else {
                    print("❌ No snapshot")
                    return
                }

                do {
                    self.user = try snapshot.data(as: AppUser.self)
                    print("✅ User fetched:", self.user ?? "nil")
                } catch {
                    print("❌ Decoding error:", error)
                }
            }

        AnalyticsService.shared.fetchAnalytics { analytics in
            self.analytics = analytics
        }
    }
}

