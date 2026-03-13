import Foundation
internal import Combine

@MainActor
final class TransactionsViewModel: ObservableObject {
    @Published var transactions: [SaleResponse] = []
    @Published var expandedIds: Set<UUID> = []
    
    @Published var startDate: Date? = nil
    @Published var endDate: Date? = nil
    @Published var minPrice: String = ""
    @Published var maxPrice: String = ""
    
    private let store = LocalSalesStore.shared
    
    func load() async {
        applyFilters()
    }
    
    func applyFilters() {
        var filtered = store.transactions
        
        if let startDate {
            filtered = filtered.filter { $0.transactionDate >= startDate }
        }
        if let endDate {
            filtered = filtered.filter { $0.transactionDate <= endDate }
        }
        if let min = Double(minPrice) {
            filtered = filtered.filter { NSDecimalNumber(decimal: $0.totalAmount).doubleValue >= min }
        }
        if let max = Double(maxPrice) {
            filtered = filtered.filter { NSDecimalNumber(decimal: $0.totalAmount).doubleValue <= max }
        }
        
        self.transactions = filtered
    }
    
    func toggleExpanded(_ id: UUID) {
        if expandedIds.contains(id) {
            expandedIds.remove(id)
        } else {
            expandedIds.insert(id)
        }
    }
}
