import SwiftUI

struct TransactionsDetailsView: View {
    @StateObject private var viewModel = TransactionsViewModel()
    
    @State private var isStartPickerOpen = false
    @State private var isEndPickerOpen = false
    
    // Colors (same as your HomePage)
    private let screenBG = Color(hex: "#E6F2FC")
    private let primary = Color(hex: "#0095DA")
    private let darkText = Color(hex: "#1A1A2E")
    private let secondaryText = Color(hex: "#8B9AAE")
    private let lightBorder = Color(hex: "#D0DAE6")
    private let fieldBG = Color(hex: "#F5F7FA")
    private let green = Color(hex: "#30B24A")
    private let lightGreen = Color(hex: "#DFF3E6")
    
    var body: some View {
        ZStack {
            screenBG.ignoresSafeArea()
            
            VStack(spacing: 16) {
                header
                titleCard
                filterCard
                listCard
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
        }
        .task { await viewModel.load() }
        .sheet(isPresented: $isStartPickerOpen) {
            datePickerSheet(title: "თარიღი", selection: $viewModel.startDate)
        }
        .sheet(isPresented: $isEndPickerOpen) {
            datePickerSheet(title: "დან", selection: $viewModel.endDate)
        }
    }
    
    private var header: some View {
        HStack {
            Image(systemName: "line.3.horizontal")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(darkText)
            
            Spacer()
            
            Image("tbc-blue")
                .resizable()
                .scaledToFit()
                .frame(width: 38, height: 34)
            
            Text("თიბისი")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(primary)
            
            Spacer()
            
            Image(systemName: "square.grid.2x2")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(darkText)
        }
        .padding(.vertical, 8)
    }
    
    private var titleCard: some View {
        HStack {
            Text("ბოლო ტრანზაქციები")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(darkText)
            Spacer()
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .background(Color.white)
        .cornerRadius(18)
    }
    
    private var filterCard: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                filterDateField(
                    label: viewModel.startDate == nil ? "თარიღი" : dateLabel(viewModel.startDate!),
                    action: { isStartPickerOpen = true }
                )
                filterDateField(
                    label: viewModel.endDate == nil ? "დან" : dateLabel(viewModel.endDate!),
                    action: { isEndPickerOpen = true }
                )
            }
            .padding(.horizontal, 6)
            
            HStack(spacing: 12) {
                filterAmountField(placeholder: "₾ მინ", text: $viewModel.minPrice)
                filterAmountField(placeholder: "₾ მ��ქს", text: $viewModel.maxPrice)
            }
            .padding(.horizontal, 6)
            
            Button {
                Task { await viewModel.load() }
            } label: {
                Text("ფილტრი")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(primary)
            }
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(18)
    }
    
    private func filterDateField(label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: "calendar")
                    .foregroundColor(secondaryText)
                Text(label)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(secondaryText)
                Spacer()
                Image(systemName: "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(secondaryText)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(fieldBG)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(lightBorder, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
    
    private func filterAmountField(placeholder: String, text: Binding<String>) -> some View {
        TextField(placeholder, text: text)
            .keyboardType(.decimalPad)
            .font(.system(size: 14, weight: .medium))
            .foregroundColor(darkText)
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(fieldBG)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(lightBorder, lineWidth: 1)
            )
    }
    
    private var listCard: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(groupedByDate, id: \.0) { date, transactions in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(date)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(secondaryText)
                        
                        ForEach(transactions) { sale in
                            transactionRow(sale)
                        }
                    }
                }
            }
            .padding(.vertical, 8)
        }
        .background(Color.white)
        .cornerRadius(18)
    }
    
    private func transactionRow(_ sale: SaleResponse) -> some View {
        VStack(spacing: 8) {
            HStack {
                Circle()
                    .fill(lightGreen)
                    .frame(width: 30, height: 30)
                    .overlay(
                        Image(systemName: "arrow.left")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(green)
                    )
                
                Text("შემოსავალი")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(darkText)
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 2) {
                    Text("+\(formatDecimal(sale.totalAmount)) ₾")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(green)
                    Text(timeString(sale.transactionDate))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(secondaryText)
                }
                
                Button {
                    viewModel.toggleExpanded(sale.id)
                } label: {
                    Image(systemName: viewModel.expandedIds.contains(sale.id) ? "chevron.up" : "chevron.down")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(secondaryText)
                }
                .buttonStyle(.plain)
            }
            
            if viewModel.expandedIds.contains(sale.id) {
                itemsTable(sale.items)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 6)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color(hex: "#EEF2F7"), lineWidth: 1)
        )
    }
    
    private func itemsTable(_ items: [SaleItem]) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text("პროდუქტი")
                Spacer()
                Text("რაოდ.")
                Text("თანხა")
            }
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(secondaryText)
            
            ForEach(items.indices, id: \.self) { idx in
                let item = items[idx]
                HStack {
                    Circle()
                        .fill(Color(hex: "#9CC8E8"))
                        .frame(width: 8, height: 8)
                    Text(item.productName)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(darkText)
                    Spacer()
                    Text("x\(item.quantity)")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(darkText)
                    Text("—")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(darkText)
                        .frame(width: 70, alignment: .trailing)
                }
            }
        }
        .padding(12)
        .background(Color(hex: "#F3F7FB"))
        .cornerRadius(12)
    }
    
    private var groupedByDate: [(String, [SaleResponse])] {
        let list = viewModel.transactions.isEmpty ? dummyTransactions : viewModel.transactions
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ka_GE")
        formatter.dateFormat = "dd MMMM, yyyy"
        let grouped = Dictionary(grouping: list) {
            formatter.string(from: $0.transactionDate)
        }
        return grouped.sorted { $0.key > $1.key }
    }
    
    private func timeString(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
    
    private func dateLabel(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM.yyyy"
        return formatter.string(from: date)
    }
    
    private func formatDecimal(_ value: Decimal) -> String {
        let number = NSDecimalNumber(decimal: value)
        let formatter = NumberFormatter()
        formatter.minimumFractionDigits = 2
        formatter.maximumFractionDigits = 2
        return formatter.string(from: number) ?? "0.00"
    }
    
    private func datePickerSheet(title: String, selection: Binding<Date?>) -> some View {
        NavigationStack {
            VStack {
                DatePicker(
                    "",
                    selection: Binding(
                        get: { selection.wrappedValue ?? Date() },
                        set: { selection.wrappedValue = $0 }
                    ),
                    displayedComponents: [.date]
                )
                .datePickerStyle(.graphical)
                .padding()
                
                Spacer()
            }
            .navigationTitle(title)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("OK") {
                        if selection.wrappedValue == nil {
                            selection.wrappedValue = Date()
                        }
                        isStartPickerOpen = false
                        isEndPickerOpen = false
                    }
                }
            }
        }
    }
    
    // ✅ Dummy data to show design (only used when backend returns empty)
    private var dummyTransactions: [SaleResponse] {
        [
            SaleResponse(
                id: UUID(),
                totalAmount: 150.00,
                transactionDate: date("2026-03-11T14:32:00Z"),
                items: [
                    SaleItem(productName: "კომპიუტერი", quantity: 1),
                    SaleItem(productName: "კლავიატურა", quantity: 2),
                    SaleItem(productName: "მაუსი", quantity: 1)
                ]
            ),
            SaleResponse(
                id: UUID(),
                totalAmount: 24.50,
                transactionDate: date("2026-03-11T12:15:00Z"),
                items: []
            ),
            SaleResponse(
                id: UUID(),
                totalAmount: 2400.00,
                transactionDate: date("2026-03-11T09:00:00Z"),
                items: []
            ),
            SaleResponse(
                id: UUID(),
                totalAmount: 38.90,
                transactionDate: date("2026-03-10T20:45:00Z"),
                items: []
            ),
            SaleResponse(
                id: UUID(),
                totalAmount: 67.30,
                transactionDate: date("2026-03-10T15:20:00Z"),
                items: [
                    SaleItem(productName: "მონიტორი", quantity: 1),
                    SaleItem(productName: "USB კაბელი", quantity: 5),
                    SaleItem(productName: "ყურსასმენი", quantity: 1),
                    SaleItem(productName: "დამტენი", quantity: 2)
                ]
            )
        ]
    }
    
    private func date(_ iso: String) -> Date {
        let f = ISO8601DateFormatter()
        return f.date(from: iso) ?? Date()
    }
}
