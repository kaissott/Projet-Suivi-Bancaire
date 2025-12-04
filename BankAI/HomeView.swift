//
//  HomeView.swift
//  BankAI
//
//  Created by Kaïss Ramirez on 03/12/2025.
//

import SwiftUI
import Charts // Indispensable pour les graphiques

var groupedExpenses: [(category: Category, amount: Double)] {
    // 1. On regroupe les transactions par catégorie
    let grouped = Dictionary(grouping: Transaction.samples.filter { $0.category != .salary }, by: { $0.category })
    
    // 2. On calcule le total pour chaque groupe
    return grouped.map { category, transactions in
        let total = transactions.reduce(0) { $0 + $1.amount }
        return (category: category, amount: total)
    }.sorted { $0.amount > $1.amount } // On trie du plus grand au plus petit
}

var totalAmount: Double {
    groupedExpenses.reduce(0) { $0 + $1.amount }
}

struct HomeView: View {
    
    @State private var selectedCount: Double?
    
    let columns = Array(repeating: GridItem(.flexible()), count: 7)
    
    // 2. La fonction qui traduit la position du doigt en Catégorie
    private var selectedCategory: (category: Category, amount: Double)? {
        guard let value = selectedCount else { return nil }
        
        var totalCumule = 0.0
        
        // On parcourt chaque part pour voir si le doigt tombe dedans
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
        VStack {
            Spacer() // <--- AJOUTÉ ICI : Pousse le contenu vers le centre
            
            Text("Vos dépenses")
                .font(.largeTitle)
                .bold()
                .padding(.bottom, 20)
            
            VStack {
                Text("Décembre 2025")
                    .font(.headline)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading)
                
                LazyVGrid(columns: columns, spacing: 15) {
                    ForEach(1...daysInCurrentMonth, id: \.self) { day in
                        
                        let transactionsDuJour = Transaction.samples.filter { transaction in
                            getDayNumber(date: transaction.date) == day && transaction.category != .salary
                        }
                        
                        ZStack {
                            if transactionsDuJour.isEmpty {
                                Text("\(day)")
                                    .foregroundStyle(.gray.opacity(0.8))
                                    .font(.caption)
                            } else {
                                HStack(spacing: 3) {
                                    if transactionsDuJour.count >= 1 {
                                        Circle()
                                            .frame(width: 6, height: 6)
                                            .foregroundStyle(transactionsDuJour[0].category.color)
                                    }
                                    
                                    if transactionsDuJour.count >= 2 {
                                        Circle()
                                            .frame(width: 6, height: 6)
                                            .foregroundStyle(transactionsDuJour[1].category.color)
                                    }
                                    
                                    if transactionsDuJour.count > 3 {
                                        Text("+")
                                            .font(.caption2)
                                            .foregroundStyle(Color(.gray))
                                            .offset(y: -0.79)
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: .infinity, minHeight: 30)
                        
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if !transactionsDuJour.isEmpty {
                                selectedDayDetails = DayDetail(dayNumber: day)
                            }
                        }
                    }
                }
                .padding()
                .background(Color.gray.opacity(0.05))
                .cornerRadius(15)
                .overlay(
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                )
                .padding(.horizontal)
                .padding(.bottom, 25)
            }
            
            ZStack {
                VStack {
                    if let selected = selectedCategory {

                        Text(selected.category.rawValue)
                            .foregroundStyle(.gray)
                        Text("\(selected.amount, specifier: "%.2f") €")
                            .font(.title2)
                            .bold()
                            .foregroundStyle(selected.category.color)
                    } else {
                        Text("Total Dépenses")
                            .foregroundStyle(.gray)
                        Text("\(groupedExpenses.reduce(0) { $0 + $1.amount }, specifier: "%.2f") €")
                            .font(.title2)
                            .bold()
                    }
                }
                
                Chart {
                    ForEach(groupedExpenses, id: \.category) { transaction in
                        SectorMark(
                            angle: .value("Montant", transaction.amount),
                            innerRadius: .ratio(0.5),
                            angularInset: 2
                        )
                        .cornerRadius(5)
                        .foregroundStyle(transaction.category.color)
                        .opacity(selectedCategory != nil && selectedCategory?.category != transaction.category ? 0.3 : 1.0)
                        
                        .annotation(position: .overlay) {
                            if transaction.amount / totalAmount > 0.07 {
                                Image(systemName: transaction.category.systemIcon)
                                    .font(.title2)
                                    .foregroundStyle(.white)
                                    .shadow(radius: 1)
                            }
                        }
                    }
                }
                .chartAngleSelection(value: $selectedCount)
                .frame(height: 300)
                .contentShape(Circle())
            }
            Spacer()
        }
        .sheet(item: $selectedDayDetails) { detail in
                  VStack(spacing: 20) {
                      // Petite poignée grise pour faire joli
                      Capsule()
                          .fill(Color.gray.opacity(0.4))
                          .frame(width: 40, height: 5)
                          .padding(.top)
                      
                      Text("Dépenses du \(detail.dayNumber)")
                          .font(.title2)
                          .bold()
                      
                      // On récupère la liste pour l'affichage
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

#Preview {
    HomeView()
}

struct DayDetail: Identifiable {
    let id = UUID()
    let dayNumber: Int
}
