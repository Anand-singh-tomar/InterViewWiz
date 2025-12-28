//
//  ProfileScreen.swift
//  IntervieWiz
//
//  Created by Anand Singh on 18/12/25.
//

import SwiftUI

import SwiftUI

struct ProfileScreen: View {
    @State var showAlert: Bool = false
    @StateObject private var viewModel = ProfileViewModel()
    @Binding var path:NavigationPath
    var body: some View {
        VStack(spacing: 0) {
            
            ScrollView(showsIndicators: false) {
                
                VStack(spacing: 20) {
                    
                    profileHeader
                    
                    statsSection
                    
                    performanceInsights
                    
                    settingsSection
                    
                    signOutButton
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 30)
            }
        }
        .onAppear {
            viewModel.loadProfile()
        }
        .background(
            LinearGradient(
                colors: [Color.blue.opacity(0.12), .white],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
        )
        .alert("Are you sure you want to logout?", isPresented: $showAlert) {
            Button("Cancel", role: .cancel) {}
            
            Button("Logout", role: .destructive) {
                //                viewModel.logout()
                //                NavigateToWelcome = true
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
extension ProfileScreen {
    
    private var profileHeader: some View {
        VStack(spacing: 12) {
            ZStack(alignment: .bottomTrailing) {

                ProfileImageView(url: URL(string: viewModel.user?.photoUrl ?? ""))

                Button {
                    print("edit")
                } label: {
                    Image(systemName: "pencil.circle.fill")
                        .resizable()
                        .frame(width: 24, height: 24)
                        .background(Color.white)
                        .clipShape(Circle())
                }
                .offset(x: 6, y: 6)
            }

            Text(viewModel.user?.name ?? "")
                .font(.system(size: 22, weight: .bold))

            Text(viewModel.user?.email ?? "")
                .font(.system(size: 14))
                .foregroundColor(.gray)
        }
        .padding(.top, 20)
    }

}
extension ProfileScreen {
    
    private var statsSection: some View {
        HStack(spacing: 12) {
            
            statCard(
                icon: "checkmark.circle.fill",
                value: "120",
                title: "Questions\nAnswered",
                color: .blue
            )
            
            statCard(
                icon: "star.fill",
                value: "7.5",
                title: "Average\nScore",
                color: .yellow
            )
            
            statCard(
                icon: "calendar",
                value: "Yesterday",
                title: "Last\nPractice",
                color: .blue
            )
        }
    }
    
    private func statCard(
        icon: String,
        value: String,
        title: String,
        color: Color
    ) -> some View {
        
        VStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 18, weight: .bold))
            
            Text(title)
                .font(.system(size: 12))
                .multilineTextAlignment(.center)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 4)
    }
}
extension ProfileScreen {
    
    private var performanceInsights: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            HStack {
                Image(systemName: "target")
                Text("Performance Insights")
                    .font(.system(size: 18, weight: .semibold))
            }
            
            HStack(spacing: 20) {
                
                donutChart
                
                VStack(alignment: .leading, spacing: 12) {
                    insightRow(icon: "slider.horizontal.3", title: "Technical Knowledge", score: "8.2")
                    insightRow(icon: "message.fill", title: "Communication", score: "7.3")
                    insightRow(icon: "doc.text.fill", title: "Clarity & Structure", score: "6.8")
                    insightRow(icon: "flame.fill", title: "Confidence", score: "6.5")
                    insightRow(icon: "lightbulb.fill", title: "Problem Solving", score: "7.0")
                }
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.06), radius: 5)
    }
    
    private var donutChart: some View {
        ZStack {
            Circle()
                .stroke(Color.blue.opacity(0.2), lineWidth: 12)
            
            Text("7.5")
                .font(.system(size: 26, weight: .bold))
        }
        .frame(width: 120, height: 120)
    }
    
    private func insightRow(icon: String, title: String, score: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 22)
            
            Text(title)
                .font(.system(size: 14))
            
            Spacer()
            
            Text(score)
                .font(.system(size: 14, weight: .semibold))
        }
    }
}
extension ProfileScreen {
    
    private var settingsSection: some View {
        VStack(spacing: 12) {
            navigationRow(icon: "slider.horizontal.3", title: "Feedback Preferences", action:{
                print()
                path.append(AppRoute.FeedbackPreferencesScreen)
            }
            )
            
            navigationRow(icon: "bookmark.fill", title: "Saved Answers", action:{
                
                print("bookmark press")
            })
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: .black.opacity(0.05), radius: 4)
    }
    
    private func toggleRow(icon: String, title: String) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
            Text(title)
            Spacer()
            Toggle("", isOn: .constant(true))
        }
    }
    
    private func navigationRow(icon: String, title: String,action: (() -> Void)?) -> some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
            Text(title)
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
        }
        .onTapGesture {
            action?()
        }
    }
}
extension ProfileScreen {
    
    private var signOutButton: some View {
        Button {
            print("Sign out tapped")
        } label: {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                Text("Sign Out")
            }
            .foregroundColor(.red)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.white)
            .cornerRadius(16)
            .shadow(color: .black.opacity(0.05), radius: 4)
        }
    }
}


struct ProfileImageView: View {
    let url: URL?

    var body: some View {
        AsyncImage(url: url) { phase in
            switch phase {
            case .empty:
                ProgressView()

            case .success(let image):
                image
                    .resizable()
                    .scaledToFill()

            case .failure:
                Image(systemName: "person.fill")

            @unknown default:
                EmptyView()
            }
        }
        .frame(width: 90, height: 90)
        .clipShape(Circle())
    }
}

#Preview {
    ProfileScreen(path: .constant(NavigationPath()))
}
