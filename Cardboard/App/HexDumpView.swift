//
//  HexDumpView.swift
//  Cardboard
//

import SwiftUI

struct HexDumpView: View {
    @State private var path = ""
    @State private var output = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("File Path") {
                    TextField("Path", text: $path)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                Section {
                    Button("Dump (first 1KB)") { dump() }
                }
                Section("Hex") {
                    ScrollView {
                        Text(output).font(.system(.caption, design: .monospaced)).frame(maxWidth: .infinity, alignment: .leading)
                    }.frame(height: 300)
                }
            }
            .navigationTitle("Hex Dump")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func dump() {
        do {
            let data = try Data(contentsOf: URL(fileURLWithPath: path))
            let slice = data.prefix(1024)
            var lines: [String] = []
            var offset = 0
            while offset < slice.count {
                let chunk = slice[offset..<min(offset + 16, slice.count)]
                let hex = chunk.map { String(format: "%02x", $0) }.joined(separator: " ")
                let ascii = chunk.map { (32...126).contains($0) ? String(UnicodeScalar($0)) : "." }.joined()
                lines.append(String(format: "%08x  %-47s  %s", offset, hex, ascii))
                offset += 16
            }
            output = lines.joined(separator: "\n")
        } catch {
            output = "Error: \(error.localizedDescription)"
        }
    }
}
