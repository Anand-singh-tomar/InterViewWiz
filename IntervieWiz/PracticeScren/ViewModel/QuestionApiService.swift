//
//  QuestionApiService.swift
//  IntervieWiz
//
//  Created by Anand Singh on 17/12/25.
//

import Foundation
final class QuestionApiService {

    private let OPENAI_API_KEY = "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"

    
    func generateQuestions1(
           interviewType: InterviewType,
           domain: String?,
           techStack: [String: [String]]?,
           focusAreas: [String],
           difficulty: String,
           count: Int
       ) async throws -> [String] {

           let techList = techStack?
               .flatMap { $0.value }
               .joined(separator: ", ") ?? ""

           let prompt = """
           You are a professional interviewer.

           Interview Type: \(interviewType.rawValue)
           Domain: \(domain ?? "General")
           Technologies: \(techList)
           Focus Areas: \(focusAreas.joined(separator: ", "))
           Difficulty: \(difficulty)
           Number of Questions: \(count)

           Rules:
           - Questions must be concise
           - One question per line
           - Suitable for spoken answers
           - No explanations

           Return ONLY valid JSON:

           {
             "questions": []
           }
           """

           let body: [String: Any] = [
               "model": "gpt-4.1-mini",
               "messages": [
                   ["role": "user", "content": prompt]
               ],
               "temperature": 0.7
           ]

           let data = try JSONSerialization.data(withJSONObject: body)
           let url = URL(string: "https://api.openai.com/v1/chat/completions")!

           var request = URLRequest(url: url)
           request.httpMethod = "POST"
           request.setValue("application/json", forHTTPHeaderField: "Content-Type")
           request.setValue("Bearer \(OPENAI_API_KEY)", forHTTPHeaderField: "Authorization")
           request.httpBody = data

           // 4️⃣ Network call
           let (responseData, _) = try await URLSession.shared.data(for: request)

           // 5️⃣ Decode OpenAI wrapper
           let openAIResponse = try JSONDecoder().decode(
               OpenAIChatResponse.self,
               from: responseData
           )

           // 6️⃣ Extract content
           let content = openAIResponse.choices.first?.message.content ?? "[]"

           // 7️⃣ Clean possible formatting
           let cleanJSON = content
               .replacingOccurrences(of: "```json", with: "")
               .replacingOccurrences(of: "```", with: "")
               .trimmingCharacters(in: .whitespacesAndNewlines)

           // 8️⃣ Decode questions
           guard let jsonData = cleanJSON.data(using: .utf8) else {
               throw NSError(domain: "Invalid JSON encoding", code: -1)
           }

           let questions = try JSONDecoder().decode([String].self, from: jsonData)
           print(questions);
           return questions
       }
    
    
    
    
    
    func generateQuestions(
        domain: String,
        techStack: [String: [String]],
        questionCount: Int = 10,
        Diffculty:String = "Medium"
    ) async throws -> [String] {
        print(domain,"domain")
        print(techStack,"techStack")
        // 1️⃣ Flatten tech stack
        let techList = techStack
            .flatMap { $0.value }
            .joined(separator: ", ")

        // 2️⃣ Prompt (STRICT JSON)
        let prompt = """
        You are an expert technical interviewer.

        Domain: \(domain)
        Technologies: \(techList)
        Difficulty:\(Diffculty)
        Generate exactly \(questionCount) interview questions.
        Mix theoretical, practical, and scenario-based questions.

        Return ONLY valid JSON in this format:
        [
          "Question 1",
          "Question 2"
        ]

        Rules:
        - No explanation
        - No markdown
        - No numbering
        """

        // 3️⃣ Request body
        let body: [String: Any] = [
            "model": "gpt-4.1-mini",
            "messages": [
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7
        ]

        let data = try JSONSerialization.data(withJSONObject: body)
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(OPENAI_API_KEY)", forHTTPHeaderField: "Authorization")
        request.httpBody = data

        // 4️⃣ Network call
        let (responseData, _) = try await URLSession.shared.data(for: request)

        // 5️⃣ Decode OpenAI wrapper
        let openAIResponse = try JSONDecoder().decode(
            OpenAIChatResponse.self,
            from: responseData
        )

        // 6️⃣ Extract content
        let content = openAIResponse.choices.first?.message.content ?? "[]"

        // 7️⃣ Clean possible formatting
        let cleanJSON = content
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        // 8️⃣ Decode questions
        guard let jsonData = cleanJSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid JSON encoding", code: -1)
        }

        let questions = try JSONDecoder().decode([String].self, from: jsonData)
        print(questions);
        return questions
    }
    
    
    func buildEvaluationPrompt(
        question: String,
        answer: String,
        domain: String,
        techStack: [String: [String]],
        interviewType: InterviewType,
        criteria: [EvaluationCriteria]
    ) -> String {

        let techList = techStack
            .flatMap { $0.value }
            .joined(separator: ", ")

        let criteriaList = criteria
            .map { $0.rawValue }
            .joined(separator: ", ")

        let interviewFocus: String = {
            switch interviewType {
            case .technical:
                return "Evaluate technical correctness, depth, and real-world applicability."
            case .communication:
                return "Evaluate clarity, articulation, and ability to explain ideas clearly."
            case .confidence:
                return "Evaluate confidence, assertiveness, and positive tone."
            case .behavioural:
                return "Evaluate decision-making, reasoning, ownership, and reflection."
            case .randomQA:
                return "Evaluate general understanding and relevance of the answer."
            }
        }()

        return """
        You are an expert interview evaluator.

        Interview Type: \(interviewType.rawValue.capitalized)
        Domain: \(domain)
        Technologies: \(techList)

        Question:
        "\(question)"

        Candidate Answer:
        "\(answer)"

        Evaluation Focus:
        \(interviewFocus)

        Evaluate the answer based ONLY on the following criteria:
        \(criteriaList)

        Return ONLY valid JSON in this exact format:

        {
          "score": Int (0-10),
          "correctness": String,
          "missing_points": String,
          "tone": String,
          "relevance": String,
          "improved_answer": String
        }

        Rules:
        - Be concise but helpful
        - No markdown
        - No explanation outside JSON
        - Score must reflect the selected criteria only
        """
    }


    func generateQuestions1(
        domain: String,
        techStack: [String: [String]],
        interviewType: InterviewType,
        questionCount: Int = 10,
        difficulty: String = "Medium"
    ) async throws -> [String] {

        let techList = techStack
            .flatMap { $0.value }
            .joined(separator: ", ")

        let focusPrompt: String

        switch interviewType {

        case .technical:
            focusPrompt = """
            Focus on technical depth, problem-solving, architecture, and real-world scenarios.
            Technologies: \(techList)
            """

        case .communication:
            focusPrompt = """
            Focus on communication skills, clarity of explanation, teamwork, and articulation.
            Ask how the candidate explains concepts to non-technical stakeholders.
            """

        case .confidence:
            focusPrompt = """
            Focus on confidence, self-belief, decision making under pressure, and handling uncertainty.
            """

        case .behavioural:
            focusPrompt = """
            Focus on past experiences, leadership, conflict resolution, ownership, and adaptability.
            Use STAR method style questions.
            """

        case .randomQA:
            focusPrompt = """
            Ask a balanced mix of technical, behavioral, situational, and exploratory questions.
            """
        }

        let prompt = """
        You are an expert interviewer.

        Domain: \(domain)
        Interview Type: \(interviewType.rawValue.capitalized)
        Difficulty: \(difficulty)

        \(focusPrompt)

        Generate exactly \(questionCount) interview questions.

        Return ONLY valid JSON in this format:
        [
          "Question 1",
          "Question 2"
        ]

        Rules:
        - No explanation
        - No markdown
        - No numbering
        """

        let body: [String: Any] = [
            "model": "gpt-4.1-mini",
            "messages": [
                ["role": "user", "content": prompt]
            ],
            "temperature": 0.7
        ]

        let data = try JSONSerialization.data(withJSONObject: body)
        let url = URL(string: "https://api.openai.com/v1/chat/completions")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(OPENAI_API_KEY)", forHTTPHeaderField: "Authorization")
        request.httpBody = data

        let (responseData, _) = try await URLSession.shared.data(for: request)

        let openAIResponse = try JSONDecoder().decode(
            OpenAIChatResponse.self,
            from: responseData
        )

        let content = openAIResponse.choices.first?.message.content ?? "[]"

        let cleanJSON = content
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let jsonData = cleanJSON.data(using: .utf8) else {
            throw NSError(domain: "Invalid JSON encoding", code: -1)
        }

        return try JSONDecoder().decode([String].self, from: jsonData)
    }


    
    func parseEvaluation(from data: Data) throws -> EvaluationResult {

        // 1️⃣ Decode outer ChatGPT response
        let chatResponse = try JSONDecoder().decode(
            OpenAIChatResponse.self,
            from: data
        )

        // 2️⃣ Extract content string
        guard let content = chatResponse.choices.first?.message.content else {
            throw NSError(domain: "AIParsing", code: 0, userInfo: [
                NSLocalizedDescriptionKey: "Missing AI content"
            ])
        }

        // 3️⃣ Convert string → Data
        let contentData = Data(content.utf8)

        // 4️⃣ Decode evaluation JSON
        return try JSONDecoder().decode(
            EvaluationResult.self,
            from: contentData
        )
    }

    func evaluateAnswer(
            question: String,
            answer: String,
            domain: String,
            techStack: [String:[String]],
            criteria: [EvaluationCriteria] = [],
            interviewType:InterviewType
        ) async throws -> EvaluationResult {

            let prompt = buildEvaluationPrompt(
                question: question,
                answer: answer,
                domain: domain,
                techStack: techStack, interviewType: interviewType, criteria: [.clarity, .confidence,.depth,.technicalAccuracy]
            )

            
            
            let body: [String: Any] = [
                "model": "gpt-4.1-mini",
                "messages": [
                    ["role": "user", "content": prompt]
                ],
                "temperature": 0.7
            ]
            let data = try JSONSerialization.data(withJSONObject: body)
            let url = URL(string: "https://api.openai.com/v1/chat/completions")!

            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request.setValue("Bearer \(OPENAI_API_KEY)", forHTTPHeaderField: "Authorization")
            request.httpBody = data
            //let responseText = try await OpenAIService.shared.sendPrompt(prompt)
            let (responseData, _) = try await URLSession.shared.data(for: request)

//            let data = Data(responseText.utf8)
            print(String(data: responseData, encoding: .utf8) ?? "No data")
           
         
          var evalutionData =  try parseEvaluation(from: responseData)
//            print(evalutionData)
            return evalutionData
        }

    
   }

    

