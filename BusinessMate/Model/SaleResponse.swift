import Foundation

struct SaleResponse: Codable, Identifiable {
    let id: UUID
    let totalAmount: Decimal
    let transactionDate: Date
    let items: [SaleItem]
}

struct SaleItem: Codable {
    let productName: String
    let quantity: Int
}
