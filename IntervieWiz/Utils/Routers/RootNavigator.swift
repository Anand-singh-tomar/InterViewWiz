//
//  RootNavigator.swift
//  IntervieWiz
//
//  Created by Anand Singh on 07/12/25.
//

import SwiftUI


enum AppRoute: Hashable {
    case dashboard
    case signup
    case signinWithEmail
    case LogInScreen
    case qustionPracticeScreen(domian:String,selectedTech: [String: [String]],InterviewType:InterviewType)
    case subCategoryScreen(domain:String)
    case ResultView(EvaluationResult:EvaluationResult1)
    case FeedbackPreferencesScreen
}



struct RootNavigator: View {

    @State private var path = NavigationPath()

    var body: some View {
        NavigationStack(path: $path) {

            // START SCREEN BASED ON USERDEFAULT
            Group {
                if let _ = UDHelper.getValue(forKey: "userID") {
                    DashboardScreen(path: $path)
                        .navigationBarBackButtonHidden(true)
                } else {
                    WelcomeScreen(path: $path)
                }
            }

            // ALL DESTINATIONS
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .signinWithEmail:
                    SignInWithEmailScreen(path: $path)
                case .signup:
                    SignUpWithEmailScreen(path: $path)
                case .dashboard:
                    DashboardScreen(path: $path)
                        .navigationBarBackButtonHidden(true)
                case .LogInScreen:
                    WelcomeScreen(path: $path)
                case .qustionPracticeScreen(domian: let domain,selectedTech: let selectedTech,InterviewType: let interViewType):
                    qustionPracticeScreen(questions: ["question1"], path: $path,domain: domain,selectedTech: selectedTech, interViewType: interViewType)
                case .subCategoryScreen(domain: let domain):
                    SubTechnologyScreen(title: "Choose Skills", subtitle: "Select all relevant skills", path: $path,domain: domain)
                case .ResultView(EvaluationResult: let EvaluationResult):
                    ResultView(evaluation: EvaluationResult,  path: $path)
                case .FeedbackPreferencesScreen:
                    FeedbackPreferencesScreen(path: $path)
                }
            }
        }
    }
}
