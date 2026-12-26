//
//  SymlinkView.swift
//  Cardboard
//

import SwiftUI

struct SymlinkView: View {
    @State private var source = ""
    @State private var dest = ""
    @State private var status = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Source") {
                    TextField("Source path", text: $source)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                Section("Destination (symlink)") {
                    TextField("Destination path", text: $dest)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                Section {
                    Button("Create Symlink") {
                        do {
                            try fm.createSymbolicLink(atPath: dest, withDestinationPath: source)
                            status = "Created."
                        } catch {
                            status = "Error: \(error.localizedDescription)"
                        }
                    }
                }
                Section("Status") { Text(status) }
            }
            .navigationTitle("Symlink Creator")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
