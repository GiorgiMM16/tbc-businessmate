//
//  LocalSalesStore.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/13/26.
//


import Foundation
internal import Combine

@MainActor
final class LocalSalesStore: ObservableObject {
    static let shared = LocalSalesStore()
    
    @Published private(set) var transactions: [SaleResponse] = []
    
    func addTransaction(items: [SaleItem], totalAmount: Decimal, date: Date = Date()) {
        let sale = SaleResponse(
            id: UUID(),
            totalAmount: totalAmount,
            transactionDate: date,
            items: items
        )
        transactions.insert(sale, at: 0)
    }
    
    var totalRevenue: Decimal {
        transactions.reduce(0) { $0 + $1.totalAmount }
    }
}
