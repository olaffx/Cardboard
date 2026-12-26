//
//  InflationView.swift
//  Cardboard
//

import SwiftUI

struct InflationView: View {
    @State private var amount = ""
    @State private var rate = ""
    @State private var years = ""

    var future: Double? {
        guard let a = Double(amount), let r = Double(rate), let y = Double(years) else { return nil }
        return a * pow(1 + r/100.0, y)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Inputs") {
                    TextField("Amount", text: $amount).keyboardType(.decimalPad)
                    TextField("Inflation Rate %", text: $rate).keyboardType(.decimalPad)
                    TextField("Years", text: $years).keyboardType(.decimalPad)
                }
                Section("Future Value") {
                    Text(future.map { String(format: "%.2f", $0) } ?? "—")
                }
            }
            .navigationTitle("Inflation")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
