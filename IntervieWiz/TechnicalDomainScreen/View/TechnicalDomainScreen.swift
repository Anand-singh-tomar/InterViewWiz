//
//  TechnicalDomainScreen.swift
//  IntervieWiz
//
//  Created by Anand Singh on 07/12/25.
//

import Foundation
import SwiftUI

struct TechnicalDomainScreen: View {

    @Binding var path: NavigationPath

    let domains = [
        "Frontend Developer",
        "Backend Developer",
        "iOS Developer",
        "Android Developer",
        "DevOps Engineer",
        "AI / ML"
    ]

    @State private var selectedDomain: String? = nil
    @State private var technologies: [String] = []
    @State private var selectedTech: String? = nil

    var body: some View {
        VStack {
            Text("Select Technical As per Domain")
                .font(.title2.bold())
                .padding()

            ScrollView {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                    ForEach(domains, id: \.self) { domain in
                        DomainCard(title: domain, isSelected: selectedDomain == domain)
                            .onTapGesture {
                                selectedDomain = domain
                                selectedTech = nil

                                // Load technologies dynamically
                                loadTechnologies(for: domain)
                            }
                    }
                }
                .padding()
            }

            if selectedDomain != nil {
                Text("Select Technology")
                    .font(.headline)
                    .padding(.top)

                ScrollView {
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                        ForEach(technologies, id: \.self) { tech in
                            DomainCard(title: tech, isSelected: selectedTech == tech)
                                .onTapGesture {
                                    selectedTech = tech
                                }
                        }
                    }
                    .padding()
                }
            }

            Spacer()

            Button("Continue") {
//                path.append(AppRoute.qustionPracticeScreen)
            }
            .disabled(selectedDomain == nil || selectedTech == nil)
            .padding()
            .frame(maxWidth: .infinity)
            .background((selectedDomain != nil && selectedTech != nil) ? Color.blue : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(12)
            .padding()
        }
    }

    // MARK: Dynamic fetch (AI/Firebase/custom)
    func loadTechnologies(for domain: String) {
        technologies = [] // reset
        
//        fetchTechnologies(for: domain) { techs in
//            self.technologies = techs
//        }
    }
}
struct DomainCard: View {
    let title: String
    let isSelected: Bool

    var body: some View {
        Text(title)
            .font(.system(size: 14, weight: .medium))
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.blue : Color.white)
            .foregroundColor(isSelected ? .white : .black)
            .cornerRadius(12)
            .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}

#Preview {
    TechnicalDomainScreen(path: .constant(NavigationPath()))
}
