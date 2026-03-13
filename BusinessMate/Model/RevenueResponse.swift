//
//  RevenueResponse.swift
//  BusinessMate
//
//  Created by Giorgi Michitashvili on 3/13/26.
//

import Foundation

struct RevenueResponse: Codable {
    let totalRevenue: Decimal
    let currency: String
    let transactionCount: Int
}
