//
//  GoogleSignInManager.swift
//  IntervieWiz
//
//  Created by Anand Singh on 16/11/25.
//

import SwiftUI
@preconcurrency import FirebaseAuth
import GoogleSignIn
import GoogleSignInSwift
import FirebaseFirestoreInternal
@MainActor
class GoogleSignInManager: ObservableObject {

    @Published var user: User? = nil

    func signIn() async {
        guard let topVC =  await UIApplication.shared.connectedScenes
            .compactMap({ ($0 as? UIWindowScene)?.keyWindow })
            .first?
            .rootViewController else { return }

        do {
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: topVC)
            let idToken = result.user.idToken?.tokenString ?? ""
            let accessToken = result.user.accessToken.tokenString

            let credential = GoogleAuthProvider.credential(
                withIDToken: idToken,
                accessToken: accessToken
            )

            let authResult = try await Auth.auth().signIn(with: credential)
            DispatchQueue.main.async { [weak self] in
                self?.user = authResult.user
            }
        }
        catch {
            print("Google Sign-In error:", error.localizedDescription)
        }
    }

    func signOut() {
        try? Auth.auth().signOut()
        GIDSignIn.sharedInstance.signOut()
        user = nil
    }
    
    
    func saveUserToFirestore(_ user: User?) {
        guard let user = user else { return }

        let db = Firestore.firestore()
        
        let userData: [String: Any] = [
            "uid": user.uid,
            "name": user.displayName ?? "",
            "email": user.email ?? "",
            "photo": user.photoURL?.absoluteString ?? "",
            "createdAt": FieldValue.serverTimestamp()
        ]

        db.collection("users").document(user.uid).setData(userData, merge: true) { error in
            if let error = error {
                print("Error saving user:", error)
            } else {
                print("User saved successfully!")
            }
        }
    }
}
