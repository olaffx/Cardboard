//
//  TouchFileView.swift
//  Cardboard
//

import SwiftUI

struct TouchFileView: View {
    @State private var path = ""
    @State private var status = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Path") {
                    TextField("File path", text: $path)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                Section {
                    Button("Touch (update mtime)") {
                        do {
                            let url = URL(fileURLWithPath: path)
                            let now = Date()
                            try fm.setAttributes([.modificationDate: now], ofItemAtPath: path)
                            status = "Updated mtime."
                        } catch {
                            status = "Error: \(error.localizedDescription)"
                        }
                    }
                }
                Section("Status") { Text(status) }
            }
            .navigationTitle("Touch File")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
