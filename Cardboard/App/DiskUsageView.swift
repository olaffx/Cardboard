//
//  DiskUsageView.swift
//  Cardboard
//

import SwiftUI

struct DiskUsageView: View {
    @State private var path = "/"
    @State private var total: Int64 = 0
    @State private var free: Int64 = 0

    var body: some View {
        NavigationStack {
            Form {
                Section("Path") {
                    TextField("Path", text: $path)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                Section {
                    Button("Measure") { measure() }
                }
                Section("Result") {
                    HStack { Text("Total"); Spacer(); Text(total.humanReadable).foregroundStyle(.secondary) }
                    HStack { Text("Free"); Spacer(); Text(free.humanReadable).foregroundStyle(.secondary) }
                    HStack { Text("Used"); Spacer(); Text((total - free).humanReadable).foregroundStyle(.secondary) }
                }
            }
            .navigationTitle("Disk Usage")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func measure() {
        if let attrs = try? fm.attributesOfFileSystem(forPath: path) {
            total = (attrs[.systemSize] as? Int64) ?? 0
            free = (attrs[.systemFreeSize] as? Int64) ?? 0
        }
    }
}
