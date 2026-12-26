//
//  ChmodView.swift
//  Cardboard
//

import SwiftUI

struct ChmodView: View {
    @State private var path = ""
    @State private var mode = "755"
    @State private var status = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Path") {
                    TextField("File path", text: $path)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                Section("Mode (octal)") {
                    TextField("e.g. 755", text: $mode)
                }
                Section {
                    Button("Apply chmod") {
                        do {
                            if let m = Int(mode, radix: 8) {
                                try fm.setAttributes([.posixPermissions: m], ofItemAtPath: path)
                                status = "Applied \(mode)."
                            } else {
                                status = "Invalid octal mode."
                            }
                        } catch {
                            status = "Error: \(error.localizedDescription)"
                        }
                    }
                }
                Section("Status") { Text(status) }
            }
            .navigationTitle("chmod")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
