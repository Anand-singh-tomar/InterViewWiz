//
//  WelcomeScreen.swift
//  IntervieWiz
//
//  Created by Anand Singh on 01/11/25.
//

import SwiftUI

struct WelcomeScreen: View {
    @StateObject var googleAuth = GoogleAuthViewModel()
    @Binding var path: NavigationPath

    @State private var navigateToDashboard = false

    var body: some View {

        ZStack {
            // 💙 Gradient Background
            LinearGradient(
                colors: [
                    Color(red: 0.93, green: 0.96, blue: 1.0),
                    Color(red: 0.78, green: 0.86, blue: 1.0)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                Spacer()

                Image("HomeIcon")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 100, height: 100)

                Text("PrepWise")
                    .font(.system(size: 34, weight: .bold))

                Text("Your AI Interview Coach")
                    .font(.system(size: 16))
                    .foregroundColor(.gray)

                Image("InterViewIcon")
                    .resizable()
                    .frame(width: 400, height: 300)
                    .scaledToFit()
                    .padding(.top, 10)

                Spacer()

                VStack(spacing: 12) {

                    // Google Button
                    Button {
                        Task {
                            await googleAuth.signIn()
                            if googleAuth.user != nil {
                                path.append(AppRoute.dashboard)
                            }
                        }
                    } label: {
                        HStack {
                            Image(systemName: "globe")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 20, height: 20)
                            Text("Login with Google")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.white)
                        .cornerRadius(10)
                        .shadow(radius: 2)
                    }

                    // Email Button
                    Button {
                        path.append(AppRoute.signinWithEmail)
                    } label: {
                        Text("Sign in with Email")
                            .font(.system(size: 16, weight: .semibold))
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
                .padding(.horizontal, 32)

                Text("Built with AI • Powered by CoreML & Firebase")
                    .font(.footnote)
                    .foregroundColor(.gray)
                    .padding(.top, 16)
                    .padding(.bottom, 20)
            }
            .multilineTextAlignment(.center)
        }
        .onAppear {
            if googleAuth.user != nil {
                path.append(AppRoute.dashboard)
            }
        }
    }
    func signInWithGoogle() async {
        await googleAuth.signIn()
               if googleAuth.user != nil {
                   navigateToDashboard = true
               }
    }
}

    
   


#Preview {
    
    WelcomeScreen(path: .constant(NavigationPath()))
}
