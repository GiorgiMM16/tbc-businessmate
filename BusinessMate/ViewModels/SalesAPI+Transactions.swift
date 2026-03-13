import Foundation

extension SalesAPI {
    func getTransactions(
        token: String,
        startDate: Date?,
        endDate: Date?,
        minPrice: Double?,
        maxPrice: Double?
    ) async throws -> [SaleResponse] {
        var components = URLComponents(string: "\(baseURL)/api/Sales/transactions")!
        var items: [URLQueryItem] = []
        
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let startDate { items.append(URLQueryItem(name: "startDate", value: iso.string(from: startDate))) }
        if let endDate { items.append(URLQueryItem(name: "endDate", value: iso.string(from: endDate))) }
        if let minPrice { items.append(URLQueryItem(name: "minPrice", value: String(minPrice))) }
        if let maxPrice { items.append(URLQueryItem(name: "maxPrice", value: String(maxPrice))) }
        components.queryItems = items.isEmpty ? nil : items
        
        var req = URLRequest(url: components.url!)
        req.httpMethod = "GET"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        guard (200...299).contains(http.statusCode) else {
            throw NSError(domain: "API", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode)"])
        }
        
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        return try decoder.decode([SaleResponse].self, from: data)
    }
    
    func getRevenue(
        token: String,
        startDate: Date?,
        endDate: Date?
    ) async throws -> RevenueResponse {
        var components = URLComponents(string: "\(baseURL)/api/Sales/revenue")!
        var items: [URLQueryItem] = []
        
        let iso = ISO8601DateFormatter()
        iso.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        
        if let startDate { items.append(URLQueryItem(name: "startDate", value: iso.string(from: startDate))) }
        if let endDate { items.append(URLQueryItem(name: "endDate", value: iso.string(from: endDate))) }
        components.queryItems = items.isEmpty ? nil : items
        
        var req = URLRequest(url: components.url!)
        req.httpMethod = "GET"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: req)
        guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        guard (200...299).contains(http.statusCode) else {
            throw NSError(domain: "API", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode)"])
        }
        
        return try JSONDecoder().decode(RevenueResponse.self, from: data)
    }
}
