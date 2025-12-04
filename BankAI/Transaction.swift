//
//  Transaction.swift
//  BankAI
//
//  Created by Kaïss Ramirez on 03/12/2025.
//

import Foundation
import SwiftUI

enum Category: String {
    
    case food = "Courses"
    case restaurant = "Restaurants"
    case leisure = "Loisirs"
    case subs = "Abonnements"
    case salary = "Salaire"
    
    var systemIcon: String {
        switch self {
        case .food: return "cart.fill"
        case .subs: return "tv.fill"
        case .restaurant : return "fork.knife"
        case .leisure: return "figure.run"
        case .salary: return "banknote.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .food: return .orange
        case .subs: return .purple
        case .restaurant : return .blue
        case .leisure: return .yellow
        case .salary: return .green
        }
    }
}

struct  Transaction: Identifiable {
    let id: UUID = UUID()
    let name: String
    let amount: Double
    let date: Date
    let category: Category
    
}

extension Transaction {
    static let samples: [Transaction] = [
        // --- AUJOURD'HUI (3 dépenses -> On doit voir 2 points et un +) ---
        Transaction(name: "Netflix", amount: 15.99, date: Date(), category: .subs),
        Transaction(name: "Burger King", amount: 12.50, date: Date(), category: .restaurant),
        Transaction(name: "Uber", amount: 25.00, date: Date(), category: .leisure),

        // --- HIER (2 dépenses -> On doit voir 2 points) ---
        // -86400 secondes = -1 jour
        Transaction(name: "Carrefour", amount: 45.30, date: Date().addingTimeInterval(-86400), category: .food),
        Transaction(name: "Tabac", amount: 14.00, date: Date().addingTimeInterval(-86400), category: .leisure),

        // --- IL Y A 3 JOURS (1 dépense -> On doit voir 1 point) ---
        Transaction(name: "Starbucks", amount: 6.50, date: Date().addingTimeInterval(-86400 * 3), category: .restaurant),

        // --- IL Y A 8 JOURS (4 dépenses -> On doit voir 2 points et un +) ---
        Transaction(name: "Cinéma", amount: 14.00, date: Date().addingTimeInterval(-86400 * 8), category: .leisure),
        Transaction(name: "Popcorn", amount: 8.50, date: Date().addingTimeInterval(-86400 * 8), category: .food),
        Transaction(name: "Parking", amount: 12.00, date: Date().addingTimeInterval(-86400 * 8), category: .leisure),
        Transaction(name: "McDo", amount: 15.00, date: Date().addingTimeInterval(-86400 * 8), category: .restaurant),

        // --- IL Y A 12 JOURS (1 dépense) ---
        Transaction(name: "Spotify", amount: 9.99, date: Date().addingTimeInterval(-86400 * 12), category: .subs),

        // --- IL Y A 20 JOURS (2 dépenses) ---
        Transaction(name: "Auchan", amount: 120.43, date: Date().addingTimeInterval(-86400 * 20), category: .food),
        Transaction(name: "Essence", amount: 60.00, date: Date().addingTimeInterval(-86400 * 20), category: .leisure),

        // --- SALAIRE (Il est caché du calendrier, donc ce jour-là (-2 jours) restera vide) ---
        Transaction(name: "Salaire", amount: 2500.00, date: Date().addingTimeInterval(-86400 * 2), category: .salary),
    ]
}
