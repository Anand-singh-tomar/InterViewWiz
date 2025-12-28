//
//  ChatGptServices.swift
//  IntervieWiz
//
//  Created by Anand Singh on 07/12/25.
//

import Foundation
class ChatGPTService {
    static let shared = ChatGPTService()
    private let apiKey = "<YOUR_OPENAI_KEY>"
    
    func evaluateAnswer(
            question: String,
            answer: String,
            completion: @escaping (EvaluationResult?) -> Void
        ) {
            
            let url = URL(string: "https://api.openai.com/v1/chat/completions")!
            
            let systemPrompt = """
            You are an interview answer evaluator. 
            Evaluate the candidate's answer strictly and return ONLY a JSON object.
            
            JSON FORMAT (VERY IMPORTANT):
            {
              "score": <0-10>,
              "correctness": "string",
              "missing_points": "string",
              "tone": "string",
              "relevance": "string",
              "final_feedback": "string",
              "improved_answer": "string"
            }
            """
            
            let userPrompt = """
            QUESTION:
            \(question)
            
            USER ANSWER:
            \(answer)
            """
            
            let body: [String: Any] = [
                "model": "gpt-4o-mini",
                "messages": [
                    ["role": "system", "content": systemPrompt],
                    ["role": "user", "content": userPrompt]
                ],
                "max_tokens": 500,
                "temperature": 0.2
            ]
            
            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
            request.httpBody = try! JSONSerialization.data(withJSONObject: body)
            
            URLSession.shared.dataTask(with: request) { data, _, error in
                
                guard let data = data else {
                    print("❌ No data received: \(error?.localizedDescription ?? "")")
                    completion(nil)
                    return
                }
                
                // Decode ChatGPT API format
                if let decoded = try? JSONDecoder().decode(OpenAIResponse.self, from: data) {
                    
                    let content = decoded.choices.first?.message.content ?? ""
                    
                    // Convert the JSON string from GPT → EvaluationResult
                    if let jsonData = content.data(using: .utf8) {
                        let evaluation = try? JSONDecoder().decode(EvaluationResult.self, from: jsonData)
                        
                        DispatchQueue.main.async {
                            completion(evaluation)
                        }
                        return
                    }
                }
                
                print("❌ Failed to decode response")
                completion(nil)
                
            }.resume()
        }
    
    func generateQuestionSet(domain: String, count: Int = 15, completion: @escaping ([String]) -> Void) {
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!
        
        let body: [String: Any] = [
            "model": "gpt-4o-mini",
            "messages": [
                [
                    "role": "system",
                    "content": "You are an expert interview question generator."
                ],
                [
                    "role": "user",
                    "content": """
                    Generate \(count) highly relevant interview questions for domain: \(domain).
                    Return ONLY a pure JSON in this exact format:

                    {
                      "questions": [
                        "question1",
                        "question2",
                        "question3"
                      ]
                    }
                    No explanation. No extra text.
                    """
                ]
            ],
            "max_tokens": 400
        ]
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.addValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try! JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, _, _ in
            
            guard let data = data else {
                completion([])
                return
            }
            
            let result = try? JSONDecoder().decode(OpenAIResponse.self, from: data)
            let jsonText = result?.choices.first?.message.content ?? ""
            
            // Convert string to JSON
            if let jsonData = jsonText.data(using: .utf8),
               let parsed = try? JSONDecoder().decode(QuestionList.self, from: jsonData) {
                DispatchQueue.main.async {
                    completion(parsed.questions)
                }
            } else {
                completion([])
            }
            
        }.resume()
    }
}

struct QuestionList: Codable {
    let questions: [String]
}



struct OpenAIResponse: Decodable {
    let choices: [Choice]

    struct Choice: Decodable {
        let message: Message
        
        struct Message: Decodable {
            let content: String
        }
    }
}




struct EvaluationResult: Codable,Equatable,Hashable {
    let score: Int
    let correctness: String
    let missing_points: String
    let tone: String
    let relevance: String
//    let final_feedback: String
    let improved_answer: String
}
