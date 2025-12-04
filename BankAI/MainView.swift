//
//  MainView.swift
//  BankAI
//
//  Created by Kaïss Ramirez on 03/12/2025.
//

import SwiftUI

struct MainView: View {
    var body: some View {
        // Le conteneur principal qui gère les onglets
        TabView {
            
            // Onglet 1 : L'Accueil
            HomeView()
                .tabItem {
                    // Ce qui s'affiche dans la barre en bas
                    Label("Accueil", systemImage: "house.fill")
                }
            
            // Onglet 2 : La Liste
            TransactionListView()
                .tabItem {
                    Label("Transactions", systemImage: "list.bullet")
                }
        }
        // Optionnel : change la couleur des icônes quand elles sont sélectionnées
        .tint(.blue)
    }
}

#Preview {
    MainView()
}
