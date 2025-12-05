//
//  HomeView.swift
//  BankAI
//
//  Created by Kaïss Ramirez on 03/12/2025.
//

import SwiftUI
import Charts // Indispensable pour les graphiques

var groupedExpenses: [(category: Category, amount: Double)] {

    let grouped = Dictionary(grouping: Transaction.samples.filter { $0.category != .salary }, by: { $0.category })
    
    return grouped.map { category, transactions in
        let total = transactions.reduce(0) { $0 + $1.amount }
        return (category: category, amount: total)
    }.sorted { $0.amount > $1.amount }
}

var totalAmount: Double {
    groupedExpenses.reduce(0) { $0 + $1.amount }
}

struct HomeView: View {
    
    @State private var selectedCount: Double?
    
    let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
    
    private var selectedCategory: (category: Category, amount: Double)? {
        guard let value = selectedCount else { return nil }
        
        var totalCumule = 0.0
        
        for item in groupedExpenses {
            totalCumule += item.amount
            if value <= totalCumule {
                return item
            }
        }
        return nil
    }
    
    func getDayNumber(date: Date) -> Int {
        Calendar.current.component(.day, from: date)
    }
    
    var daysInCurrentMonth: Int {
        let range = Calendar.current.range(of: .day, in: .month, for: Date())
        return range?.count ?? 30
    }
    
    @State private var selectedDayDetails: DayDetail?

    
    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                
                Text("BankAI")
                    .font(.system(size: 40, weight: .bold, design: .rounded))
                    .foregroundStyle(.blue) // Ton bleu ciel
                    .padding(.top, 20)
                    .padding(.bottom, 20)
                
                VStack {
                    Text("Décembre 2025")
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading)
                    
                    Divider()
                        .padding(.bottom, 5)
                    
                    LazyVGrid(columns: columns, spacing: 20) { // spacing: 20 pour aérer les lignes verticalement
                        ForEach(1...daysInCurrentMonth, id: \.self) { day in
                            
                            let transactionsDuJour = Transaction.samples.filter { transaction in
                                getDayNumber(date: transaction.date) == day && transaction.category != .salary
                            }
                            
                            let plusGrosseDepense = transactionsDuJour.max { $0.amount < $1.amount }
                            
                            VStack(spacing: 5) {
                                Text("\(day)")
                                    .font(.system(size: 18, weight: .bold))
                                    .foregroundStyle(.primary)
                                
                                if let depense = plusGrosseDepense {
                                    Capsule()
                                        .fill(depense.category.color)
                                        .frame(width: 16, height: 3)
                                } else {
                                    Capsule()
                                        .fill(.clear)
                                        .frame(width: 16, height: 3)
                                }
                                Divider()
                                    .background(Color.gray.opacity(0))
                            }
                            // Zone de clic large et confortable
                            .frame(maxWidth: .infinity)
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if !transactionsDuJour.isEmpty {
                                    selectedDayDetails = DayDetail(dayNumber: day)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 10)
                    .background(Color.gray.opacity(0.03))
                    .cornerRadius(15)
                    .padding(.horizontal)
                    .padding(.bottom, 2)
                }
                
                ZStack {
                    // 1. Le Texte au milieu (Fixe maintenant)
                    VStack {
                        Text("Total Dépenses")
                            .font(.subheadline)
                            .foregroundStyle(.gray)
                        
                        Text("\(totalAmount, specifier: "%.2f") €")
                            .font(.title) // Bien gros
                            .bold()
                            .foregroundStyle(.primary)
                    }
                    
                    // 2. Le Graphique (Décoratif uniquement)
                    Chart(groupedExpenses, id: \.category) { transaction in
                        SectorMark(
                            angle: .value("Montant", transaction.amount),
                            innerRadius: .ratio(0.65), // J'ai agrandi le trou pour bien voir le texte
                            angularInset: 2 // Petit espace blanc entre les parts
                        )
                        .cornerRadius(5)
                        .foregroundStyle(transaction.category.color)
                        // PLUS d'opacité conditionnelle, plus d'annotations. Juste la couleur.
                    }
                    .frame(height: 250)
                }
                .padding(.vertical, 15)
                
                
                // --- LA LISTE DÉTAILLÉE (En dessous) ---
                VStack(spacing: 20) { // Espace entre les lignes
                    ForEach(groupedExpenses, id: \.category) { item in
                        HStack {
                            // A. Le point de couleur
                            Circle()
                                .fill(item.category.color)
                                .frame(width: 12, height: 12)
                            
                            // B. Le Nom de la catégorie
                            Text(item.category.rawValue)
                                .font(.body)
                                .fontWeight(.medium) // Un peu plus gras que la normale
                            
                            Spacer() // Pousse le prix à droite
                            
                            // C. Le Montant
                            Text("\(item.amount, specifier: "%.2f") €")
                                .bold()
                                .foregroundStyle(.primary)
                        }
                        // Petit trait de séparation discret sous chaque ligne (optionnel)
                        Divider()
                            .background(Color.gray.opacity(0.1))
                    }
                }
                .padding(.horizontal)
            }
            .sheet(item: $selectedDayDetails) { detail in
                VStack(spacing: 20) {
                    Capsule()
                        .fill(Color.gray.opacity(0.4))
                        .frame(width: 40, height: 5)
                        .padding(.top)
                    
                    Text("Dépenses du \(detail.dayNumber)")
                        .font(.title2)
                        .bold()
                    
                    let list = Transaction.samples.filter {
                        getDayNumber(date: $0.date) == detail.dayNumber && $0.category != .salary
                    }
                    
                    List(list) { transaction in
                        HStack {
                            Image(systemName: transaction.category.systemIcon)
                                .foregroundStyle(transaction.category.color)
                                .font(.title3)
                                .frame(width: 30)
                            
                            VStack(alignment: .leading) {
                                Text(transaction.name)
                                    .font(.headline)
                            }
                            
                            Spacer()
                            
                            Text("- \(transaction.amount, specifier: "%.2f") €")
                                .bold()
                                .foregroundStyle(.red)
                        }
                    }
                    .listStyle(.plain)
                }
                .presentationDetents([.medium, .large]) // La feuille prend la moitié de l'écran
            }
        }
    }
}

#Preview {
    HomeView()
}

struct DayDetail: Identifiable {
    let id = UUID()
    let dayNumber: Int
}
