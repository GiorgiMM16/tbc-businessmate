//
//  AiParsedSaleResponse.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/13/26.
//

import Foundation

struct AiParsedSaleResponse: Codable {
    let products: [AiParsedSaleItem]
    let totalAmount: Decimal
}

struct AiParsedSaleItem: Codable {
    let productName: String
    let quantity: Int
}
