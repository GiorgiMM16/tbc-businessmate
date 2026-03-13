//
//  HomePageViewModel 2.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/13/26.
//


import Foundation
import FirebaseAuth
internal import Combine

@MainActor
final class HomePageViewModel: ObservableObject {
    @Published private(set) var revenue: Decimal = 0
    @Published private(set) var currency: String = "GEL"
    
    private let api = SalesAPI()
    private let store = LocalSalesStore.shared
    private var pendingTask: Task<Void, Never>?
    
    var revenueDisplay: String {
        let number = NSDecimalNumber(decimal: revenue)
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimumFractionDigits = 0
        formatter.maximumFractionDigits = 2
        return formatter.string(from: number) ?? "0"
    }
    
    func loadRevenue() async {
        // ✅ local first
        revenue = store.totalRevenue
        
        // ✅ still tries server for real value
        do {
            let token = try await fetchIdToken()
            let response = try await api.getRevenue(token: token)
            self.revenue = response.totalRevenue
            self.currency = response.currency
        } catch {
            print("Revenue load failed (using local):", error)
        }
    }
    
    func scheduleAutoSubmit(
        product1: String,
        amount1: String,
        product2: String,
        amount2: String,
        fee: String
    ) {
        pendingTask?.cancel()
        pendingTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 700_000_000)
            guard !Task.isCancelled else { return }
            await self?.submitNow(
                product1: product1,
                amount1: amount1,
                product2: product2,
                amount2: amount2,
                fee: fee
            )
        }
    }
    
    func submitNow(
        product1: String,
        amount1: String,
        product2: String,
        amount2: String,
        fee: String
    ) async {
        let items = buildItems(
            product1: product1,
            amount1: amount1,
            product2: product2,
            amount2: amount2
        )
        
        let total = parseDecimal(fee)
        guard !items.isEmpty || total > 0 else { return }
        
        // ✅ local store for demo
        store.addTransaction(items: items, totalAmount: total)
        revenue = store.totalRevenue
        
        // ✅ still push to server
        do {
            let token = try await fetchIdToken()
            let request = ManualSaleRequest(items: items, totalAmount: total)
            try await api.postManualSale(token: token, request: request)
        } catch {
            print("Submit failed (server), local saved:", error)
        }
    }
    
    func addLocalSale(items: [SaleItem], totalAmount: Decimal) {
        guard !items.isEmpty || totalAmount > 0 else { return }
        store.addTransaction(items: items, totalAmount: totalAmount)
        revenue = store.totalRevenue
        
        // ✅ also push server for code review
        Task {
            do {
                let token = try await fetchIdToken()
                let request = ManualSaleRequest(items: items, totalAmount: totalAmount)
                try await api.postManualSale(token: token, request: request)
            } catch {
                print("Submit failed (server), local saved:", error)
            }
        }
    }
    
    func sendVoiceText(_ text: String) async {
        do {
            let token = try await fetchIdToken()
            let request = VoiceSaleRequest(transcribedText: text)
            let response = try await api.postVoiceSale(token: token, request: request)
            print("AI parsed:", response.products, "total:", response.totalAmount)
        } catch {
            print("Voice send failed:", error)
        }
    }
    
    private func buildItems(
        product1: String,
        amount1: String,
        product2: String,
        amount2: String
    ) -> [SaleItem] {
        var items: [SaleItem] = []
        
        let q1 = Int(amount1.trimmingCharacters(in: .whitespaces)) ?? 0
        if !product1.trimmingCharacters(in: .whitespaces).isEmpty, q1 > 0 {
            items.append(SaleItem(productName: product1, quantity: q1))
        }
        
        let q2 = Int(amount2.trimmingCharacters(in: .whitespaces)) ?? 0
        if !product2.trimmingCharacters(in: .whitespaces).isEmpty, q2 > 0 {
            items.append(SaleItem(productName: product2, quantity: q2))
        }
        
        return items
    }
    
    private func parseDecimal(_ value: String) -> Decimal {
        let cleaned = value.replacingOccurrences(of: ",", with: ".")
        return Decimal(string: cleaned) ?? 0
    }
    
    private func fetchIdToken() async throws -> String {
        if Auth.auth().currentUser == nil {
            try await Task.sleep(nanoseconds: 300_000_000)
        }
        guard let user = Auth.auth().currentUser else {
            throw NSError(domain: "Auth", code: 401, userInfo: [NSLocalizedDescriptionKey: "User not logged in"])
        }
        
        return try await withCheckedThrowingContinuation { continuation in
            user.getIDTokenForcingRefresh(true) { token, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                continuation.resume(returning: token ?? "")
            }
        }
    }
}