import SwiftUI

struct SubTechnologyScreen: View {
    var domain:String = ""
    @StateObject private var viewModel: SubTechnologyViewModel
    @Binding var path: NavigationPath
    var onNext: (([String: [String]]) -> Void)?

    init(
        title: String,
        subtitle: String,
        path: Binding<NavigationPath>,
        onNext: (([String: [String]]) -> Void)? = nil,
        domain:String? = nil
    ) {
        _viewModel = StateObject(
            wrappedValue: SubTechnologyViewModel(
                title: title,
                subtitle: subtitle
            )
        )
        self._path = path
        self.onNext = onNext
        self.domain = domain ?? ""
    }

    var body: some View {
        ZStack {

            LinearGradient(
                colors: [Color(red: 0.93, green: 0.96, blue: 1.0), .white],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            if viewModel.isLoading {
                ProgressView("Loading technologies...")
            } else if !viewModel.errorMessage.isEmpty {
                Text(viewModel.errorMessage)
                    .foregroundColor(.red)
            } else if let categories = viewModel.categories {

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 26) {

                        VStack(spacing: 6) {
                            Text(viewModel.title)
                                .font(.system(size: 28, weight: .bold))
                            Text(viewModel.subtitle)
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 30)

                        ForEach(categories.keys.sorted(), id: \.self) { category in
                            VStack(alignment: .leading, spacing: 10) {

                                Text(category)
                                    .font(.system(size: 20, weight: .semibold))
                                    .padding(.leading, 20)

                                LazyVGrid(
                                    columns: [GridItem(.flexible()), GridItem(.flexible())],
                                    spacing: 16
                                ) {
                                    ForEach(categories[category] ?? [], id: \.self) { tech in
                                        TechCard(
                                            title: tech,
                                            isSelected: viewModel.isSelected(
                                                category: category,
                                                tech: tech
                                            )
                                        )
                                        .onTapGesture {
                                            viewModel.toggleSelection(
                                                category: category,
                                                tech: tech
                                            )
                                        }
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }

                        Spacer(minLength: 120)
                    }
                }
            }

            // NEXT BUTTON
            VStack {
                Spacer()
                Button {
                    let selected = viewModel.getSelectedTechnologies()
                    onNext?(selected)
                    
                    path.append(AppRoute.qustionPracticeScreen(domian: domain, selectedTech: selected, InterviewType: .technical))
                } label: {
                    Text("Next")
                        .font(.system(size: 18, weight: .semibold))
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(viewModel.isNextEnabled ? Color.blue : Color.blue.opacity(0.4))
                        .foregroundColor(.white)
                        .cornerRadius(24)
                        .padding(.horizontal, 24)
                }
                .disabled(!viewModel.isNextEnabled)
                .padding(.bottom, 20)
            }
        }
        .task {
            await viewModel.loadCategories(domain: domain)
        }
    }
}



// MARK: - Card UI
struct TechCard: View {
    let title: String
    let isSelected: Bool
    
    var body: some View {
        Text(title)
            .font(.system(size: 16, weight: .medium))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.white)
            .foregroundColor(.black)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(isSelected ? Color.blue : Color.gray.opacity(0.3),
                            lineWidth: isSelected ? 2 : 1)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 5, x: 0, y: 3)
            .scaleEffect(isSelected ? 1.03 : 1.0)
            .animation(.spring(response: 0.2), value: isSelected)
    }
}


#Preview {
    SubTechnologyScreen(
        title: "Choose Skills",
        subtitle: "Select all relevant skills",
//        categories: [
//            "Languages": ["Kotlin", "Java"],
//            "Frameworks / Components": ["Jetpack Compose", "XML UI", "ViewModel", "XML UI5", "ViewModel3", "XML UI22", "ViewModel25", "XML UI2", "ViewModel", "XML UI3", "ViewModel4", "XML UI554", "ViewvModel5554", "XML UI55", "ViewModel4", "XML UI", "ViewModel", "XML UI", "ViewModel"],
//            "Architecture": ["MVVM", "MVI"],
//            "Networking": ["Retrofit", "Ktor"],
//            "Build System": ["Gradle"]
//        ],
        path: .constant(NavigationPath())
    ) { selected in
        print("Selected: \(selected)")
    }
}
