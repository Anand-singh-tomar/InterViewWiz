//
//  SignInWithEmailViewModel.swift
//  IntervieWiz
//
//  Created by Anand Singh on 16/11/25.
//

import Foundation
import FirebaseAuth
import SwiftUI

@MainActor
class EmailAuthViewModel: ObservableObject {
    @Published var user: User?
    @Published var errorMessage: String?
    @Published var isLoading = false

    // MARK: Sign Up
    func signUp(with request: SignUpRequest) async -> Bool {
        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await Auth.auth().createUser(withEmail: request.email, password: request.password)

            self.user = result.user
            print(self.user)
            // Save user locally
            
            try await UserRepository.shared.createUserIfNeeded(
                uid: self.user!.uid,
                name: request.fullName,
                email: request.email,
                photoUrl: nil
               )
            
            UserDefaults.standard.set(result.user.email, forKey: "userEmail")
            UserDefaults.standard.set(request.fullName, forKey: "fullName")
            UserDefaults.standard.setValue(user?.uid, forKey: "userID")
            return true
        } catch {
            self.errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: Login
    func signIn(email: String, password: String) async -> Bool {
        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await Auth.auth().signIn(withEmail: email, password: password)
            self.user = result.user

            // Save login session
            UserDefaults.standard.set(email, forKey: "userEmail")
            UserDefaults.standard.set( self.user?.displayName, forKey: "fullName")
            UserDefaults.standard.setValue(user?.uid, forKey: "userID")
            try await UserRepository.shared.createUserIfNeeded(
                uid: self.user!.uid,
                name: self.user?.displayName ?? "Unknown",
                   email: email,
                photoUrl: user?.photoURL?.absoluteString
               )
            return true
        } catch {
            self.errorMessage = error.localizedDescription
            return false
        }
    }

    // MARK: Logout
    func logout() {
        try? Auth.auth().signOut()
        self.user = nil
        UserDefaults.standard.removeObject(forKey: "userEmail")
    }
}
