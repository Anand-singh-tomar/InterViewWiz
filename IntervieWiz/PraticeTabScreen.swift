import SwiftUI

import SwiftUI

import SwiftUI

struct PracticeScreen: View {

    @Binding var path: NavigationPath

    @State private var selectedCategory = "HR Round"
    @State private var selectedTechnicalDomain: String?

    // HR Popup State
    @State private var showHRPopup = false
    @State private var selectedHRType: InterviewType?

    let categories = ["HR Round", "Technical Round", "Behavioral Round"]

    let technicalDomains = [
        "Frontend Developer",
        "Backend Developer",
        "iOS Developer",
        "Android Developer",
        "AI / ML",
        "DevOps Engineer",
        "Mobile App Developer"
    ]

    var body: some View {
        ZStack {

            LinearGradient(
                colors: [
                    Color(red: 0.94, green: 0.97, blue: 1),
                    Color(red: 0.80, green: 0.88, blue: 1)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 24) {

                // MARK: Header
                VStack(alignment: .leading) {
                    Text("Practice")
                        .font(.largeTitle.bold())
                    Text("Improve your interview skills")
                        .foregroundColor(.gray)
                }
                .padding(.horizontal)

                // MARK: Category Selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 14) {
                        ForEach(categories, id: \.self) { category in
                            PracticeCategoryChip(
                                title: category,
                                isSelected: selectedCategory == category
                            )
                            .onTapGesture {
                                selectedCategory = category
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                // MARK: HR Cards
                if selectedCategory == "HR Round" {
                    VStack(spacing: 16) {

                        PracticeOptionCard(
                            icon: "bubble.left.fill",
                            title: "Communication Skills",
                            subtitle: "Improve clarity & fluency",
                            color: .purple
                        )
                        .onTapGesture {
                            selectedHRType = .communication
                            showHRPopup = true
                        }

                        PracticeOptionCard(
                            icon: "face.smiling.fill",
                            title: "Confidence Booster",
                            subtitle: "Practice positive speaking",
                            color: .green
                        )
                        .onTapGesture {
                            selectedHRType = .confidence
                            showHRPopup = true
                        }

                        PracticeOptionCard(
                            icon: "questionmark.circle.fill",
                            title: "Random Q&A",
                            subtitle: "Instant interview questions",
                            color: .orange
                        )
                        .onTapGesture {
                            selectedHRType = .randomQA
                            showHRPopup = true
                        }
                    }
                    .padding(.horizontal)
                }

                // MARK: Technical Domains
                if selectedCategory == "Technical Round" {
                    LazyVGrid(
                        columns: [GridItem(.flexible()), GridItem(.flexible())],
                        spacing: 12
                    ) {
                        ForEach(technicalDomains, id: \.self) { domain in
                            DomainChip(
                                title: domain,
                                isSelected: selectedTechnicalDomain == domain
                            )
                            .onTapGesture {
                                selectedTechnicalDomain = domain
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                Spacer()

                // MARK: Start Button (ONLY for Technical)
                if selectedCategory == "Technical Round" {
                    Button {
                        path.append(
                            AppRoute.subCategoryScreen(
                                domain: selectedTechnicalDomain ?? ""
                            )
                        )
                    } label: {
                        Text("Start Practice")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(16)
                    }
                    .padding(.horizontal)
                    .padding(.bottom)
                    .disabled(selectedTechnicalDomain == nil)
                    .opacity(selectedTechnicalDomain == nil ? 0.5 : 1)
                }
            }
        }
        // MARK: HR Full Screen Popup
        .fullScreenCover(item: $selectedHRType) { type in
            HRRoundPracticeScreen(type: type) {
                selectedHRType = nil
                path.append(AppRoute.qustionPracticeScreen(domian: "HR Round", selectedTech: [:], InterviewType:type))
            }
        }
    }
}



// MARK: - Practice Category Chip
struct PracticeCategoryChip: View {
    let title: String
    let isSelected: Bool

    var body: some View {
        Text(title)
            .font(.system(size: 14, weight: .medium))
            .padding(.vertical, 10)
            .padding(.horizontal, 18)
            .background(isSelected ? Color.blue.opacity(0.9) : Color.white)
            .foregroundColor(isSelected ? .white : .gray)
            .cornerRadius(20)
            .shadow(color: Color.gray.opacity(isSelected ? 0.2 : 0.1),
                    radius: 5, x: 0, y: 3)
    }
}

// MARK: - Practice Option Card
struct PracticeOptionCard: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 30))
                .foregroundColor(color)
                .frame(width: 40)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                Text(subtitle)
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }

            Spacer()
        }
        .padding()
        .background(Color.white)
        .cornerRadius(20)
        .shadow(color: Color.gray.opacity(0.15), radius: 5, x: 0, y: 2)
    }
}


struct DomainChip: View {
    let title: String
    let isSelected: Bool

    var body: some View {
        Text(title)
            .font(.system(size: 14, weight: .medium))
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity)
            .background(isSelected ? Color.blue.opacity(0.9) : Color.white)
            .foregroundColor(isSelected ? .white : .gray)
            .cornerRadius(14)
            .shadow(color: Color.gray.opacity(isSelected ? 0.25 : 0.15),
                    radius: 5, x: 0, y: 2)
    }
}

#Preview {
    PracticeScreen(path: .constant(NavigationPath()))
}
