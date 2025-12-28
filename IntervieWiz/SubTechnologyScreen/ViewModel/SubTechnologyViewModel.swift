//
//  SubTechnologyViewModel.swift
//  IntervieWiz
//
//  Created by Anand Singh on 12/12/25.
//

import Foundation
import SwiftUI

@MainActor
final class SubTechnologyViewModel: ObservableObject {

    // MARK: - Input
    let title: String
    let subtitle: String

    // Category → Technologies
    @Published var categories: [String: [String]]? = [:]
    @Published var isLoading: Bool = false
    @Published var errorMessage: String = ""
    // MARK: - Selection State
    @Published private(set) var selectedItems: [String: [String]] = [:]

    // MARK: - UI State
    var isNextEnabled: Bool {
        !selectedItems.isEmpty
    }

    // MARK: - Init
    init(
        title: String,
        subtitle: String,
//        categories: [String: [String]]
    ) {
        self.title = title
        self.subtitle = subtitle
//        self.categories = categories
    }

    // MARK: - Selection Logic
    func toggleSelection(category: String, tech: String) {
        var items = selectedItems[category] ?? []

        if items.contains(tech) {
            items.removeAll { $0 == tech }
        } else {
            items.append(tech)
        }

        if items.isEmpty {
            selectedItems.removeValue(forKey: category)
        } else {
            selectedItems[category] = items
        }
    }

    func isSelected(category: String, tech: String) -> Bool {
        selectedItems[category]?.contains(tech) ?? false
    }

    // MARK: - Output
    func getSelectedTechnologies() -> [String: [String]] {
        selectedItems
    }

    func resetSelection() {
        selectedItems.removeAll()
    }
    
    func loadCategories(domain: String) async {
        isLoading = true
        errorMessage = ""

        do {
            categories = try await SubTechnologyApiService().fetchCategories(domain: domain)
        } catch {
            errorMessage = "Failed to load categories"
            print(error)
        }

        isLoading = false
    }

}

