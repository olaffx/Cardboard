//
//  AreaConvView.swift
//  Cardboard
//

import SwiftUI

struct AreaConvView: View {
    @State private var sqm = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Square Meters") { TextField("m²", text: $sqm).keyboardType(.decimalPad) }
                if let v = Double(sqm) {
                    Section("Results") {
                        HStack { Text("cm²"); Spacer(); Text(String(format: "%.4f", v * 10000)) }
                        HStack { Text("km²"); Spacer(); Text(String(format: "%.6f", v / 1e6)) }
                        HStack { Text("ft²"); Spacer(); Text(String(format: "%.4f", v * 10.7639)) }
                        HStack { Text("acres"); Spacer(); Text(String(format: "%.6f", v / 4046.86)) }
                    }
                }
            }
            .navigationTitle("Area")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
