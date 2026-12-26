//
//  FileHashView.swift
//  Cardboard
//

import SwiftUI
import CryptoKit

struct FileHashView: View {
    @State private var path = ""
    @State private var result = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("File Path") {
                    TextField("Path", text: $path)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                Section {
                    Button("Hash (SHA-256)") { hashFile() }
                }
                Section("Result") {
                    Text(result).font(.system(.caption, design: .monospaced))
                }
            }
            .navigationTitle("File Hash")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func hashFile() {
        do {
            let data = try Data(contentsOf: URL(fileURLWithPath: path))
            let digest = SHA256.hash(data: data)
            result = digest.map { String(format: "%02x", $0) }.joined()
        } catch {
            result = "Error: \(error.localizedDescription)"
        }
    }
}
