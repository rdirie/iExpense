//
//  ContentView.swift
//  iExpense
//
//  Created by Rayyan Dirie on 9/5/25.
//

import Observation
import SwiftUI

struct ExpenseItem: Identifiable, Codable {
    var id = UUID()
    let name: String
    let type: String
    let amount: Double
}

@Observable
class Expenses {
    var items = [ExpenseItem]() {
        didSet {
            if let encoded = try? JSONEncoder().encode(items){
                UserDefaults.standard.set(encoded, forKey: "Items")
            }
        }
    }
    init(){
        if let savedItems = UserDefaults.standard.data(forKey: "Items"){
            if let decodedItems = try? JSONDecoder().decode([ExpenseItem].self, from: savedItems) {
                items = decodedItems
                return
            }
        }
    }
}

struct ContentView: View {
    @State private var expenses = Expenses()
    @State private var showingAddExpense = false
    
    let currencyCode = Locale.current.currency?.identifier
    
    var body: some View {
        NavigationStack{
            List {
                Section(header: Text("Personal").font(.title3)){
                    ForEach(expenses.items.filter { $0.type == "Personal" }) { item in
                        HStack{
                            VStack(alignment: .leading){
                                Text(item.name).font(.headline)
                                
                                Text(item.type)
                            }
                            Spacer()
                            
                            Text(item.amount, format: .currency(code: currencyCode ?? "USD"))
                                .foregroundColor(colorForAmount(item.amount))
                        }
                    }
                    .onDelete { indexSet in
                        removeItems(at: indexSet, for: "Personal")
                    }
                }
                Section(header: Text("Business").font(.title3)){
                    ForEach(expenses.items.filter { $0.type == "Business" }) { item in
                        HStack{
                            VStack(alignment: .leading){
                                Text(item.name).font(.headline)
                                
                                Text(item.type)
                            }
                            Spacer()
                            
                            Text(item.amount, format: .currency(code: currencyCode ?? "USD"))
                                .foregroundColor(colorForAmount(item.amount))
                        }
                    }
                    .onDelete { indexSet in
                        removeItems(at: indexSet, for: "Business")
                    }
                }
            }
            .navigationTitle("iExpense")
            .toolbar {
                Button("Add Expense", systemImage: "plus") {
                    showingAddExpense = true
                }
            }
            .sheet(isPresented: $showingAddExpense){
                AddView(expenses: expenses)
            }
        }
    }
    
    func removeItems(at offsets: IndexSet, for type: String) {
        let filteredItems = expenses.items.enumerated().filter { $0.element.type == type }
        let indicesToRemove = offsets.map { filteredItems[$0].offset }
        for index in indicesToRemove.sorted(by: >) {
            expenses.items.remove(at: index)
        }
    }
    func colorForAmount(_ amount: Double) -> Color {
        switch amount {
        case ..<10:
            return Color.green
        case ..<100:
            return Color.orange
        default:
            return Color.red
        }
    }

}

#Preview {
    ContentView()
}
