//
//  Sales+Voice.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/13/26.
//

import Foundation

extension SalesAPI {
    func postVoiceSale(token: String, request: VoiceSaleRequest) async throws -> AiParsedSaleResponse {
        let url = URL(string: "\(baseURL)/api/Sales/voice")!
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.httpBody = try JSONEncoder().encode(request)

        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        guard (200...299).contains(http.statusCode) else {
            throw NSError(domain: "API", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode)"])
        }

        return try JSONDecoder().decode(AiParsedSaleResponse.self, from: data)
    }
}
