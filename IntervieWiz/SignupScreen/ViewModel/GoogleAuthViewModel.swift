//
//  GoogleAuthViewModel.swift
//  IntervieWiz
//
//  Created by Anand Singh on 16/11/25.
//

import SwiftUI
import FirebaseAuth
import GoogleSignIn

@MainActor
class GoogleAuthViewModel: ObservableObject {
    @Published var user: User?

    func signIn() async {
        
        guard let rootVC = UIApplication.shared.connectedScenes
            .compactMap({ $0 as? UIWindowScene })
            .flatMap({ $0.windows })
            .first(where: { $0.isKeyWindow })?
            .rootViewController else {
            print("❌ No root VC found")
            return
        }

        do {
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)
            guard let idToken = result.user.idToken?.tokenString else { return }

            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: result.user.accessToken.tokenString
            )

            let authResult = try await Auth.auth().signIn(with: credential)
            guard let firebaseUser = authResult.user as? FirebaseAuth.User else { return }
            self.user = firebaseUser
            try await UserRepository.shared.createUserIfNeeded(
                   uid: firebaseUser.uid,
                   name: firebaseUser.displayName ?? "Unknown",
                   email: firebaseUser.email ?? "",
                   photoUrl: firebaseUser.photoURL?.absoluteString
               )
            print("Logged in as: \(authResult.user.email ?? "")")
            saveUserToUserDefaults(user: firebaseUser)
        }
        catch(let error) {
            print("❌ Google Login Error:", error.localizedDescription)
        }
    }
    
    private func saveUserToUserDefaults(user: User) {
           UserDefaults.standard.setValue(user.uid, forKey: "userID")
           UserDefaults.standard.setValue(user.displayName ?? "", forKey: "userName")
           UserDefaults.standard.setValue(user.email ?? "", forKey: "userEmail")
           UserDefaults.standard.setValue(user.photoURL?.absoluteString ?? "", forKey: "userPhoto")

           UserDefaults.standard.synchronize()

           print("📌 User saved to UserDefaults successfully!")
       }
}
