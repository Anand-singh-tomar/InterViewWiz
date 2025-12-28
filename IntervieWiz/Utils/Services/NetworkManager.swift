//
//  NetworkManager.swift
//  IntervieWiz
//
//  Created by Anand Singh on 07/12/25.
//

import Foundation

import Foundation

// Example Technology model
struct TechnologyResponse: Codable {
    let domain: String
    let technologies: [String]
}

class NetworkManager {
    
    // MARK: - Singleton
    static let shared = NetworkManager()
    private init() {} // Prevent others from creating instances
    
    // MARK: - Fetch Technology Data
    func fetchTechnologyData(domain: String, completion: @escaping (TechnologyResponse?) -> Void) {
        
        let headers = [
            "x-rapidapi-key": "bc138b996fmsh60767d68f69df5ep1bf8dfjsna9c958541efa",
            "x-rapidapi-host": "technologies-api.p.rapidapi.com"
        ]
        guard let url = URL(string: "https://technologies-api.p.rapidapi.com/api/v1/domain/technologies?domain=\(domain)") else {
            print("Invalid URL")
            completion(nil)
            return
        }
        
        var request = URLRequest(url: url, cachePolicy: .useProtocolCachePolicy, timeoutInterval: 10.0)
        request.httpMethod = "GET"
        request.allHTTPHeaderFields = headers
        
        let session = URLSession.shared
        let dataTask = session.dataTask(with: request) { data, response, error in
            if let error = error {
                print("Error fetching data:", error)
                completion(nil)
                return
            }
            
            guard let data = data else {
                print("No data received")
                completion(nil)
                return
            }
            
            do {
                let decoder = JSONDecoder()
                print(data)
                let technologies = try decoder.decode(TechnologyResponse.self.self, from: data)
                print(technologies)
                completion(technologies)
            } catch {
                print("Error decoding JSON:", error)
                completion(nil)
            }
        }
        
        dataTask.resume()
    }
}
