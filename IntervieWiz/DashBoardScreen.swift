//
//  DashBoardScreen.swift
//  IntervieWiz
//
//  Created by Anand Singh on 01/11/25.
//

import SwiftUI

struct DashboardScreen: View {
    @State private var selectedTabIndex = 0
    @StateObject private var viewModel = EmailAuthViewModel()
    @State private var showAlert: Bool = false
    @State private var NavigateToWelcome: Bool = false
    @State private var alertMessage: String = ""
    @Binding var path:NavigationPath
    var body: some View {
            ZStack {
                // 💙 Background Gradient
                LinearGradient(
                    colors: [
                        Color(red: 0.93, green: 0.96, blue: 1.0),
                        Color(red: 0.78, green: 0.86, blue: 1.0)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()
                VStack{
                    if selectedTabIndex == 1 {
                        PracticeScreen(path: $path)
                    }
                    else if selectedTabIndex == 2 {
                        //                ProfileScreen()
                    }
                    else if selectedTabIndex == 3 {
                        ProfileScreen(path: $path)
//                        Button {
//                            showAlert = true
//                            //                        viewModel.logout()
//                        } label: {
//                            Text("Logout")
//                                .frame(width: 120, height: 40, alignment: .center)
//                        }
                        
                        
                    }else {
                        
                        VStack(spacing: 24) {
                            // 👋 Header
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Hi, Anand 👋")
                                    .font(.system(size: 28, weight: .bold))
                                    .foregroundColor(.black)
                                
                                Text("Ready for today’s mock interview?")
                                    .font(.system(size: 16))
                                    .foregroundColor(.gray)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.horizontal, 24)
                            .padding(.top, 40)
                            
                            // 🧩 Feature Cards
                            VStack(spacing: 16) {
                                DashboardCardView(
                                    iconName: "mic.fill",
                                    title: "Start Mock Interview",
                                    subtitle: "Practice HR, Technical, or Behavioral",
                                    buttonTitle: "Start Now",
                                    buttonColor: .blue) {
                                        selectedTabIndex = 1
                                    }
                                
                                DashboardCardView(
                                    iconName: "chart.bar.fill",
                                    title: "Performance Dashboard",
                                    subtitle: "Track your improvement over time",
                                    buttonTitle: "View Insights",
                                    buttonColor: .blue
                                )
                                
                                DashboardCardView(
                                    iconName: "gearshape.fill",
                                    title: "Customize Feedback",
                                    subtitle: "Choose focus areas – Communication, Confidence, Technical",
                                    buttonTitle: "Edit Preferences",
                                    buttonColor: .blue
                                )
                            }
                            .padding(.horizontal, 20)
                            
                            Spacer()
                            
                            //  Footer
                            Text("Every mock makes you better!")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundColor(.black.opacity(0.7))
                                .padding(.bottom, 8)
                            
                            // 📱 Bottom Navigation
                            
                            
                        }
                    }
                    Spacer()
                    HStack {
                        NavBarItem(icon: "house.fill", title: "Home", isActive: selectedTabIndex == 0)
                            .onTapGesture { selectedTabIndex = 0 }
                        
                        NavBarItem(icon: "mic", title: "Practice", isActive: selectedTabIndex == 1)
                            .onTapGesture { selectedTabIndex = 1 }
                        
                        NavBarItem(icon: "chart.bar", title: "Analytics", isActive: selectedTabIndex == 2)
                            .onTapGesture { selectedTabIndex = 2 }
                        
                        NavBarItem(icon: "person.crop.circle", title: "Profile", isActive: selectedTabIndex == 3)
                            .onTapGesture { selectedTabIndex = 3 }
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal, 20)
                    .background(Color.white)
                    .cornerRadius(20)
                    .shadow(color: Color.black.opacity(0.1), radius: 5, x: 0, y: -2)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
                }
            }
            .navigationDestination(isPresented: $NavigateToWelcome) {
//                WelcomeScreen()
            }
            .alert("Are you sure you want to logout?", isPresented: $showAlert) {
                Button("Cancel", role: .cancel) {}
                
                Button("Logout", role: .destructive) {
                    viewModel.logout()
                    NavigateToWelcome = true
                }
            } message: {
                Text("You will be redirected to the welcome screen.")
            }
            .navigationBarBackButtonHidden(true)
            .toolbar(.hidden, for: .navigationBar)
        }
    
}

// 🧩 Reusable Card Component
struct DashboardCardView: View {
    let iconName: String
    let title: String
    let subtitle: String
    let buttonTitle: String
    let buttonColor: Color
    var onTap: (() -> Void)?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: iconName)
                    .font(.system(size: 24))
                    .foregroundColor(.blue)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            
            Button(action: {
                print("\(buttonTitle) tapped")
                onTap?()
            }) {
                Text(buttonTitle)
                    .font(.system(size: 15, weight: .semibold))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(buttonColor)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.gray.opacity(0.15), radius: 5, x: 0, y: 2)
    }
}

// 📊 Bottom Nav Item
struct NavBarItem: View {
    let icon: String
    let title: String
    var isActive: Bool = false
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(isActive ? .blue : .gray)
            Text(title)
                .font(.caption)
                .foregroundColor(isActive ? .blue : .gray)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    DashboardScreen(path: .constant(NavigationPath()))
}
