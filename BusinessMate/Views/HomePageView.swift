import SwiftUI

struct HomePageView: View {
    // MARK: - State
    @State private var isBalanceHidden = false
    @State private var selectedCard = "TBC Card"
    
    @State private var rows: [ProductRow] = [
        ProductRow(),
        ProductRow()
    ]
    @State private var fee: String = "0.00"
    
    @State private var isVoiceSheetPresented = false
    
    @StateObject private var viewModel = HomePageViewModel()
    
    // MARK: - Constants (colors from SVG)
    private let screenBG = Color(hex: "#E6F2FC")
    private let primary = Color(hex: "#0095DA")
    private let button = Color(hex: "#03C6FF")
    private let darkText = Color(hex: "#1A1A2E")
    private let secondaryText = Color(hex: "#8896A6")
    private let placeholder = Color(hex: "#C0C8D4")
    private let lightBorder = Color(hex: "#D0DAE6")
    private let fieldBG = Color(hex: "#F5F7FA")
    
    var body: some View {
        ZStack {
            screenBG.ignoresSafeArea()
            
            VStack(spacing: 20) {
                header
                balanceCard
                formCard
                actionButton
                Spacer(minLength: 10)
                micButton
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
        }
        .task {
            await viewModel.loadRevenue()
        }
        .sheet(isPresented: $isVoiceSheetPresented) {
            VoicePopupView { text in
                Task {
                    await viewModel.sendVoiceText(text)
                }
                isVoiceSheetPresented = false
            }
        }
    }
    
    // MARK: - Header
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
    
    // MARK: - Balance Card
    private var balanceCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("მიმდინარე თვის შემოსავალი")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(secondaryText)
                    
                    HStack(alignment: .firstTextBaseline, spacing: 6) {
                        Text(isBalanceHidden ? "••••" : viewModel.revenueDisplay)
                            .font(.system(size: 34, weight: .bold))
                            .foregroundColor(darkText)
                        
                        Text("₾")
                            .font(.system(size: 18, weight: .bold))
                            .foregroundColor(darkText)
                    }
                }
                
                Spacer()
                
                Button {
                    isBalanceHidden.toggle()
                } label: {
                    Image(systemName: isBalanceHidden ? "eye" : "eye.slash")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(secondaryText)
                }
                .buttonStyle(.plain)
            }
            
            HStack {
                Menu {
                    Button("TBC Card") { selectedCard = "TBC Card" }
                    Button("TBC Card 2") { selectedCard = "TBC Card 2" }
                } label: {
                    HStack(spacing: 8) {
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(primary, lineWidth: 1)
                            .frame(width: 48, height: 32)
                            .overlay(
                                Image(systemName: "creditcard")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(primary)
                            )
                        VStack(alignment: .leading, spacing: 2) {
                            Text("ბარათი")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(darkText)
                            Text(selectedCard)
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(secondaryText)
                        }
                    }
                }
                .buttonStyle(.plain)
                
                Spacer()
                
                Text("\(viewModel.revenueDisplay) ₾")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(darkText)
            }
            
            NavigationLink {
                TransactionsDetailsView()
            } label: {
                Text("დეტალურად")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(primary)
            }
            .buttonStyle(.plain)
        }
        .padding(18)
        .background(Color.white)
        .cornerRadius(18)
    }
    
    // MARK: - Form Card
    private var formCard: some View {
        VStack(spacing: 16) {
            ForEach(rows.indices, id: \.self) { index in
                HStack(spacing: 16) {
                    formField(title: "პროდუქტი", text: bindingProduct(index), placeholder: "შეიყვანე...")
                    formField(title: "რაოდენობა", text: bindingQuantity(index), placeholder: "0")
                }
            }
            
            formField(title: "ჯამი", text: $fee, placeholder: "0.00 ₾")
            
            Divider()
                .background(lightBorder)
            
            HStack {
                Text("ჯამური თანხა:")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(darkText)
                Spacer()
                Text("\(totalAmount) ₾")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(darkText)
            }
        }
        .padding(18)
        .background(Color.white)
        .cornerRadius(18)
    }
    
    // MARK: - Action Button
    private var actionButton: some View {
        Button {
            let items = rows
                .filter { !$0.product.trimmingCharacters(in: .whitespaces).isEmpty }
                .compactMap { row -> SaleItem? in
                    let qty = Int(row.quantity.trimmingCharacters(in: .whitespaces)) ?? 0
                    return qty > 0 ? SaleItem(productName: row.product, quantity: qty) : nil
                }
            
            viewModel.addLocalSale(items: items, totalAmount: parseDecimal(fee))
            
            rows = [ProductRow(), ProductRow()]
            fee = "0.00"
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "creditcard")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.white)
                Text("შეიყვანე ნავაჭრი")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(button)
            .cornerRadius(18)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Mic Button
    private var micButton: some View {
        Button {
            isVoiceSheetPresented = true
        } label: {
            Circle()
                .fill(button)
                .frame(width: 64, height: 64)
                .overlay(
                    Image(systemName: "mic.fill")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundColor(.white)
                )
                .padding(.bottom, 12)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Helpers
    private func formField(title: String, text: Binding<String>, placeholder: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(secondaryText)
            
            TextField(placeholder, text: text)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(darkText)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)
                .background(fieldBG)
                .cornerRadius(10)
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(lightBorder, lineWidth: 1)
                )
        }
    }
    
    private var totalAmount: String {
        String(format: "%.2f", NSDecimalNumber(decimal: parseDecimal(fee)).doubleValue)
    }
    
    private func parseDecimal(_ value: String) -> Decimal {
        let cleaned = value.replacingOccurrences(of: ",", with: ".")
        return Decimal(string: cleaned) ?? 0
    }
    
    private func bindingProduct(_ index: Int) -> Binding<String> {
        Binding(
            get: { rows[index].product },
            set: { newValue in
                rows[index].product = newValue
                addRowIfNeeded()
            }
        )
    }
    
    private func bindingQuantity(_ index: Int) -> Binding<String> {
        Binding(
            get: { rows[index].quantity },
            set: { newValue in
                rows[index].quantity = newValue
                addRowIfNeeded()
            }
        )
    }
    
    private func addRowIfNeeded() {
        guard let last = rows.last else { return }
        if !last.product.trimmingCharacters(in: .whitespaces).isEmpty ||
            !last.quantity.trimmingCharacters(in: .whitespaces).isEmpty {
            rows.append(ProductRow())
        }
    }
}

struct ProductRow {
    var product: String = ""
    var quantity: String = ""
}

#Preview {
    HomePageView()
}
