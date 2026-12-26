//
//  FindDuplicatesView.swift
//  Cardboard
//

import SwiftUI
import CryptoKit

struct FindDuplicatesView: View {
    @State private var path = ""
    @State private var groups: [[String]] = []
    @State private var scanning = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Root") {
                    TextField("Path", text: $path)
                        .disableAutocorrection(true)
                        .textInputAutocapitalization(.never)
                }
                Section {
                    Button("Find Duplicates") { scan() }
                }
                if scanning { ProgressView() }
                Section("Duplicate Groups (\(groups.count))") {
                    ForEach(groups.indices, id: \.self) { i in
                        VStack(alignment: .leading) {
                            Text("Group \(i+1) (\(groups[i].count) files)").font(.caption.weight(.semibold))
                            ForEach(groups[i], id: \.self) { f in
                                Text(f).font(.caption2).lineLimit(1)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Find Duplicates")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func scan() {
        scanning = true
        DispatchQueue.global(qos: .userInitiated).async {
            var hashToFiles: [String: [String]] = [:]
            if let enumerator = fm.enumerator(atPath: path) {
                for case let file as String in enumerator {
                    let full = path + "/" + file
                    var isDir: ObjCBool = false
                    if fm.fileExists(atPath: full, isDirectory: &isDir), !isDir.boolValue,
                       let data = try? Data(contentsOf: URL(fileURLWithPath: full)) {
                        let digest = SHA256.hash(data: data)
                        let h = digest.map { String(format: "%02x", $0) }.joined()
                        hashToFiles[h, default: []].append(full)
                    }
                }
            }
            let dupGroups = hashToFiles.values.filter { $0.count > 1 }
            DispatchQueue.main.async {
                groups = Array(dupGroups)
                scanning = false
            }
        }
    }
}
