//
//  FeedbackPreferencesScreen.swift
//  IntervieWiz
//
//  Created by Anand Singh on 22/12/25.
//

import SwiftUI

struct FeedbackPreferencesScreen: View {

    @StateObject private var vm = FeedbackPreferencesViewModel()
    @Binding var path: NavigationPath
    var body: some View {
        
        if !vm.loader {
            
            VStack(spacing: 24) {
                
                FocusAreaSection(
                    areas: vm.allFocusAreas,
                    selected: vm.focusAreas,
                    onTap: vm.toggleFocus
                )
                
                QuestionLimitSection(
                    value: $vm.questionLimit
                )
                
                DifficultySection(
                    selected: $vm.difficulty
                )
                TimeLimitSection(
                    
                    value: $vm.timeLimit
                )
                Spacer()
                
                SaveButton {
                    savePreferences()
                }
            }
            .padding()
            .navigationTitle("Feedback Preferences")
        }else{
            ProgressView("saving Preferences...")
                
        }
    }

    private func savePreferences() {
        Task{
            await vm.savePRefrencetoDb()
        }
    }
}
struct FocusAreaSection: View {

    let areas: [String]
    let selected: Set<String>
    let onTap: (String) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            SectionTitle("Focus Areas")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())]) {
                ForEach(areas, id: \.self) { area in
                    FocusChip(
                        title: area,
                        isSelected: selected.contains(area)
                    ) {
                        onTap(area)
                    }
                }
            }
        }
    }
}
struct FocusChip: View {

    let title: String
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack {
                if isSelected {
                    Image(systemName: "checkmark")
                }
                Text(title)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.blue : Color.gray.opacity(0.15))
            .foregroundColor(isSelected ? .white : .black)
            .cornerRadius(16)
        }
    }
}
struct QuestionLimitSection: View {

    @Binding var value: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            SectionTitle("Question Limit")

            HStack {
                StepButton(icon: "minus") {
                    value = max(1, value - 1)
                }

                Text("\(value)")
                    .font(.title2)
                    .frame(width: 60)

                StepButton(icon: "plus") {
                    if(value < 20){
                        value += 1
                    }
                    
                }
//                .frame(minWidth: 0,maxWidth: .infinity,alignment: .center)
            }
        }
    }
}

struct TimeLimitSection: View {

    @Binding var value: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            SectionTitle("Time Limit")

            HStack {
                StepButton(icon: "minus") {
                    value = max(1, value - 1)
                }

                Text("\(value) Minutes")
                    .font(.title2)
//                    .frame(minWidth: 0,maxWidth: .infinity,alignment: .center)

                StepButton(icon: "plus") {
                    if(value < 30){
                        value += 1
                    }
                    
                }
//                .frame(minWidth: 0,maxWidth: .infinity)
            }
            
        }
    }
}




struct StepButton: View {
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .frame(width: 44, height: 44)
                .background(Color.gray.opacity(0.15))
                .cornerRadius(12)
        }
    }
}

struct DifficultySection: View {

    @Binding var selected: DifficultyLevel

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            SectionTitle("Difficulty Level")

            HStack {
                ForEach(DifficultyLevel.allCases, id: \.self) { level in
                    DifficultyButton(
                        title: level.rawValue.capitalized,
                        isSelected: selected == level
                    ) {
                        selected = level
                    }
                }
            }
        }
    }
}

struct DifficultyButton: View {

    let title: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isSelected ? Color.blue : Color.gray.opacity(0.15))
                .foregroundColor(isSelected ? .white : .black)
                .cornerRadius(14)
        }
    }
}
struct SaveButton: View {

    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text("Save Preferences")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(22)
        }
    }
}
struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.headline)
    }
}

#Preview {
    FeedbackPreferencesScreen(path: .constant(NavigationPath()))
}
