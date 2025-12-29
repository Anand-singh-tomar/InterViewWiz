//
//  SubTechnologyApiService.swift
//  IntervieWiz
//
//  Created by Anand Singh on 17/12/25.
//

import Foundation

struct OpenAIChatResponse: Decodable {
    let choices: [Choice]

    struct Choice: Decodable {
        let message: Message
    }

    struct Message: Decodable {
        let content: String
    }
}

struct TechnologyCategories: Codable {
    let Languages: [String]
    let Frameworks_Components: [String]
    let Architecture: [String]
    let Networking: [String]
    let Build_System: [String]

    enum CodingKeys: String, CodingKey {
        case Languages
        case Frameworks_Components = "Frameworks / Components"
        case Architecture
        case Networking
        case Build_System = "Build System"
    }

    var categories: [String: [String]] {
        [
            "Languages": Languages,
            "Frameworks / Components": Frameworks_Components,
            "Architecture": Architecture,
            "Networking": Networking,
            "Build System": Build_System
        ]
    }
}
class SubTechnologyApiService {
    
    let OPENAI_API_KEY = Bundle.main.infoDictionary?["OPENAI_API_KEY"] as? String
    func fetchCategories(domain: String) async throws -> [String: [String]] {

        let prompt = """
        Return ONLY valid JSON in this exact format:

        {
          "Languages": [],
          "Frameworks / Components": [],
          "Architecture": [],
          "Networking": [],
          "Build System": []
        }

        Domain: \(domain)
        """

        let body: [String: Any] = [
            "model": "gpt-4.1-mini",
            "messages": [
                ["role": "user", "content": prompt]
            ],
            "temperature": 0
        ]

        let data = try JSONSerialization.data(withJSONObject: body)
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(OPENAI_API_KEY)", forHTTPHeaderField: "Authorization")
        request.httpBody = data

        let (responseData, _) = try await URLSession.shared.data(for: request)

        //  Decode OpenAI wrapper
        let openAIResponse = try JSONDecoder().decode(OpenAIChatResponse.self, from: responseData)

        //  Extract content
        let content = openAIResponse.choices.first?.message.content ?? "{}"

        //  Clean JSON
        let cleanJSON = content
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        //  Decode to model
        let categoryData = Data(cleanJSON.utf8)
        let categoriesModel = try JSONDecoder().decode(TechnologyCategories.self, from: categoryData)
         print(categoriesModel,"categoriesModel")
        //  RETURN AS DICTIONARY 
        return categoriesModel.categories
    }


}
