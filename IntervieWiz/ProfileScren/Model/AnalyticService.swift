//
//  AnalyticService.swift
//  IntervieWiz
//
//  Created by Anand Singh on 19/12/25.
//

import Foundation
import FirebaseFirestore
import FirebaseAuth

final class AnalyticsService {

    static let shared = AnalyticsService()
    private let db = Firestore.firestore()

    private init() {}

    func fetchAnalytics(completion: @escaping (AnalyticsModel?) -> Void) {
        guard let uid = Auth.auth().currentUser?.uid else {
            completion(nil)
            return
        }

        db.collection("analytics")
            .document(uid)
            .getDocument { snapshot, _ in
                guard let data = snapshot,
                      let analytics = try? data.data(as: AnalyticsModel.self)
                else {
                    completion(nil)
                    return
                }

                completion(analytics)
            }
    }
}
