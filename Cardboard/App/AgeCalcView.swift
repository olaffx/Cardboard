//
//  AgeCalcView.swift
//  Cardboard
//

import SwiftUI

struct AgeCalcView: View {
    @State private var birth = Date()

    var age: (y: Int, m: Int, d: Int) {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: birth, to: Date())
        return (c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Birthdate") {
                    DatePicker("Born", selection: $birth, displayedComponents: .date)
                }
                Section("Age") {
                    Text("\(age.y) years, \(age.m) months, \(age.d) days")
                }
            }
            .navigationTitle("Age Calculator")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
