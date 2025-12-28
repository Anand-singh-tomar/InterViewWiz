//
//  SignUpWithEmailScreen.swift
//  IntervieWiz
//
//  Created by Anand Singh on 01/11/25.
//

import SwiftUI

struct SignUpWithEmailScreen: View {
    @State private var fullName: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var isSecure: Bool = true
    @State private var isConfirmSecure: Bool = true
    @StateObject private var viewModel = EmailAuthViewModel()
    @State private var showAlert = false
    @State private var alertMessage = ""
    @State private var navigateToDashboard = false
    @State private var navigateToSignin = false
    @Binding var path: NavigationPath
    var body: some View {
            ZStack {
                // 💙 Gradient Background
                if viewModel.isLoading {
                    Color.black.opacity(0.3)
                        .ignoresSafeArea()
                    
                    ProgressView("Please wait…")
                        .padding()
                        .background(Color.white)
                        .cornerRadius(12)
                        .shadow(radius: 5)
                }
                LinearGradient(
                    colors: [
                        Color(red: 0.93, green: 0.96, blue: 1.0),
                        Color(red: 0.78, green: 0.86, blue: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                
                VStack(spacing: 24) {
                    Spacer()
                    
                    // 🧠 Title
                    VStack(spacing: 8) {
                        Text("Create Account")
                            .font(.title)
                            .fontWeight(.bold)
                            .foregroundColor(.black)
                        
                        Text("Join PrepWise to start your AI interview journey.")
                            .font(.subheadline)
                            .foregroundColor(.gray)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                    }
                    
                    // 🧍‍♂️ Full Name
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Full Name")
                            .font(.caption)
                            .foregroundColor(.gray)
                        TextField("Enter your full name", text: $fullName)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    .padding(.horizontal, 32)
                    
                    // 📩 Email Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Email")
                            .font(.caption)
                            .foregroundColor(.gray)
                        TextField("Enter your email", text: $email)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                    }
                    .padding(.horizontal, 32)
                    
                    //  Password Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Password")
                            .font(.caption)
                            .foregroundColor(.gray)
                        HStack {
                            if isSecure {
                                SecureField("Create password", text: $password)
                            } else {
                                TextField("Create password", text: $password)
                            }
                            
                            Button(action: {
                                withAnimation { isSecure.toggle() }
                            }) {
                                Image(systemName: isSecure ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(10)
                        .background(Color.white)
                        .cornerRadius(10)
                        .shadow(color: Color.gray.opacity(0.1), radius: 3, x: 0, y: 2)
                    }
                    .padding(.horizontal, 32)
                    
                    // 🔒 Confirm Password Field
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Confirm Password")
                            .font(.caption)
                            .foregroundColor(.gray)
                        HStack {
                            if isConfirmSecure {
                                SecureField("Re-enter password", text: $confirmPassword)
                            } else {
                                TextField("Re-enter password", text: $confirmPassword)
                            }
                            
                            Button(action: {
                                withAnimation { isConfirmSecure.toggle() }
                            }) {
                                Image(systemName: isConfirmSecure ? "eye.slash.fill" : "eye.fill")
                                    .foregroundColor(.gray)
                            }
                        }
                        .padding(10)
                        .background(Color.white)
                        .cornerRadius(10)
                        .shadow(color: Color.gray.opacity(0.1), radius: 3, x: 0, y: 2)
                    }
                    .padding(.horizontal, 32)
                    
                    // 🔘 Sign Up Button
                    Button(action: {
                        perfomSignUp()
                    }) {
                        Text("Sign Up")
                            .font(.system(size: 16, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                            .padding(.horizontal, 32)
                    }
                    
                    //  Already have account
                    HStack {
                        Text("Already have an account?")
                            .foregroundColor(.gray)
                        Button("sign in", action: {
                            navigateToSignin = true
                            path.append(AppRoute.signinWithEmail)
                        })
                        
                        .foregroundColor(.blue)
                        .fontWeight(.medium)
                    }
                    
                    Spacer()
                    
                    // ⚙️ Footer
                    Text("Built with AI • Powered by CoreML & Firebase")
                        .font(.footnote)
                        .foregroundColor(.gray)
                        .padding(.bottom, 20)
                }
                .alert(alertMessage, isPresented: $showAlert) {
                    Button("OK", role: .cancel) { }
                }
           
        }
    }
    func showAlert(message:String){
        self.showAlert = true
        self.alertMessage = message
    }
    
    func perfomSignUp() {
        Task {
            // MARK: Validation
            guard !fullName.isEmpty else { showAlert(message: "Enter full name"); return }
            guard !email.isEmpty && isValidEmail(email) else { showAlert(message: "Enter email"); return }
            guard password.count >= 6 else { showAlert(message: "Password must be 6+ characters"); return }
            guard password == confirmPassword else { showAlert(message: "Passwords do not match"); return }
            let success = await viewModel.signUp(with: SignUpRequest(fullName: fullName, email: email, password: password))
            
            if success {
                alertMessage = "Account created successfully!"
                
                navigateToDashboard = true
                path.append(AppRoute.dashboard)
               
            } else {
                alertMessage = viewModel.errorMessage ?? "Something went wrong"
                showAlert = true
            }
        }
    }
    
    func isValidEmail(_ email: String) -> Bool {
        let emailRegEx =
        #"^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$"#

        return NSPredicate(format: "SELF MATCHES %@", emailRegEx)
            .evaluate(with: email)
    }
}

#Preview {
    SignUpWithEmailScreen(path: .constant(NavigationPath()))
}
