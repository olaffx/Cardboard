//
//  BMRView.swift
//  Cardboard
//

import SwiftUI

struct BMRView: View {
    @State private var weight = ""
    @State private var height = ""
    @State private var age = ""
    @State private var male = true

    var bmr: Double? {
        guard let w = Double(weight), let h = Double(height), let a = Double(age) else { return nil }
        if male { return 88.362 + 13.397*w + 4.799*h - 5.677*a }
        else { return 447.593 + 9.247*w + 3.098*h - 4.330*a }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Sex") {
                    Picker("", selection: $male) {
                        Text("Male").tag(true)
                        Text("Female").tag(false)
                    }.pickerStyle(.segmented)
                }
                Section("Inputs") {
                    TextField("Weight (kg)", text: $weight).keyboardType(.decimalPad)
                    TextField("Height (cm)", text: $height).keyboardType(.decimalPad)
                    TextField("Age", text: $age).keyboardType(.numberPad)
                }
                Section("BMR (kcal/day)") {
                    Text(bmr.map { String(format: "%.0f", $0) } ?? "—")
                }
            }
            .navigationTitle("BMR Calculator")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
