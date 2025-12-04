//
//  ContentView.swift
//  BankAI
//
//  Created by Kaïss Ramirez on 03/12/2025.
//

import SwiftUI

struct TransactionListView: View {
    // On crée une variable qui contient nos données de test
    // Le 'var' signifie que cette liste pourra changer (ajout/suppression)
    @State private var transactions: [Transaction] = Transaction.samples
    
    var body: some View {
        NavigationStack {
            List(transactions) { transaction in
                // C'est ici qu'on dessine CHAQUE ligne (cellule)
                HStack {
                    // 1. L'image (le logo)
                    Image(systemName: transaction.category.systemIcon)
                        .font(.title2)
                        .foregroundColor(transaction.category.color)
                        .padding(10)
                        .background(Color.gray.opacity(0.1)) // Un petit fond gris léger
                        .clipShape(Circle()) // On rend le fond rond
                    
                    // 2. Le nom et la catégorie
                    VStack(alignment: .leading) {
                        Text(transaction.name)
                            .font(.headline) // Gras
                        Text(transaction.category.rawValue)
                            .font(.caption) // Petit
                            .foregroundColor(.gray)
                    }
                    
                    
                    Spacer() // Pousse le prix vers la droite
                    
                    // 3. Le montant
                    Text("\(transaction.amount, specifier: "%.2f") €")
                        .bold()
                }
            }
            .navigationTitle("Mon Budget") // Le titre en haut
        }
    }
}

#Preview {
    TransactionListView()
}
