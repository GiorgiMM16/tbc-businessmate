import Foundation

struct ManualSaleRequest: Encodable {
    let items: [SaleItem]
    let totalAmount: Decimal
}


struct SalesAPI {
    let baseURL = URL(string: "https://test.lovesolfege.cc")!
    
    func getRevenue(token: String) async throws -> RevenueResponse {
        var request = URLRequest(url: baseURL.appendingPathComponent("/api/Sales/revenue"))
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        if let http = response as? HTTPURLResponse {
            print("GET /revenue -> \(http.statusCode)")
            if let body = String(data: data, encoding: .utf8) {
                print("Response body:", body)
            }
        }
        
        try validate(response: response)
        
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(RevenueResponse.self, from: data)
    }
    
    func postManualSale(token: String, request: ManualSaleRequest) async throws {
        var req = URLRequest(url: baseURL.appendingPathComponent("/api/Sales/manual"))
        req.httpMethod = "POST"
        req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let encoder = JSONEncoder()
        encoder.keyEncodingStrategy = .convertToSnakeCase
        req.httpBody = try encoder.encode(request)
        
        let (data, response) = try await URLSession.shared.data(for: req)
        
        if let http = response as? HTTPURLResponse {
            print("POST /manual -> \(http.statusCode)")
            if let body = String(data: data, encoding: .utf8) {
                print("Response body:", body)
            }
        }
        
        try validate(response: response)
    }
    
    private func validate(response: URLResponse) throws {
        guard let http = response as? HTTPURLResponse else { return }
        if !(200...299).contains(http.statusCode) {
            throw NSError(domain: "API", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: "HTTP \(http.statusCode)"])
        }
    }
}
