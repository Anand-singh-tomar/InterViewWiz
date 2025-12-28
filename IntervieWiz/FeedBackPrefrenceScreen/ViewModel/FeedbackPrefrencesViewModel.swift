//
//  FeedbackPrefrencesViewModel.swift
//  IntervieWiz
//
//  Created by Anand Singh on 22/12/25.
//

import Foundation
final class FeedbackPreferencesViewModel: ObservableObject {
@Published var loader: Bool = false
    @Published var focusAreas: Set<String> = ["Technical"]
    @Published var questionLimit: Int = 10
    @Published var difficulty: DifficultyLevel = .medium
    @Published var timeLimit:Int = 30

    let allFocusAreas = ["Technical", "Communication", "Confidence", "Clarity"]

    func toggleFocus(_ area: String) {
        if focusAreas.contains(area) {
            focusAreas.remove(area)
        } else {
            focusAreas.insert(area)
        }
    }
    
    func savePRefrencetoDb() async{
        do {
            loader = true
            let userID = UDHelper.getValue(forKey: "userID") as! String
            print(userID)
            try await UserRepository.shared.savePreferences(userId: userID, preferences: UserPreferences(focusAreas: focusAreas.sorted(), questionLimit: questionLimit, difficulty: difficulty.rawValue, timeLimit: timeLimit))
            loader = false
        }catch(let error){
            print(error)
            loader = false
        }
    }
}
