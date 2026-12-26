//
//  ProfilesView.swift
//  Cardboard
//

import SwiftUI

struct ProfilesView: View {
    @StateObject private var gp = GPStore.shared
    @EnvironmentObject var mgr: CardboardManager

    @State private var profiles: [String] = []
    @State private var newProfileName = ""
    @State private var showNew = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Button("Save Current Preferences as Profile") {
                        showNew = true
                    }
                } header: {
                    HeaderLabel("Profiles", symbol: "person.2")
                } footer: {
                    Text("Profiles snapshot your current GlobalPreferences tweaks so you can switch between looks.")
                }

                Section {
                    if profiles.isEmpty {
                        Text("No saved profiles.").foregroundStyle(.secondary)
                    } else {
                        ForEach(profiles, id: \.self) { name in
                            HStack {
                                Text(name)
                                Spacer()
                                Button("Apply") {
                                    applyProfile(name)
                                }
                                .buttonStyle(.bordered)
                                Button(role: .destructive) {
                                    deleteProfile(name)
                                } label: {
                                    Image(systemName: "trash")
                                }
                                .buttonStyle(.borderless)
                            }
                        }
                    }
                } header: {
                    HeaderLabel("Saved", symbol: "bookmark")
                }
            }
            .navigationTitle("Tweak Profiles")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { refresh() }
            .alert("New Profile", isPresented: $showNew) {
                TextField("Name", text: $newProfileName)
                Button("Save") { saveProfile() }
                Button("Cancel", role: .cancel) { newProfileName = "" }
            }
        }
    }

    private var profilesDir: URL {
        AppURL.backups.appendingPathComponent("Profiles")
    }

    private func refresh() {
        try? fm.createDirectoryIfNeeded(at: profilesDir)
        let items = (try? fm.contentsOfDirectory(at: profilesDir, includingPropertiesForKeys: nil)) ?? []
        profiles = items.filter { $0.pathExtension == "plist" }.map { $0.deletingPathExtension().lastPathComponent }.sorted()
    }

    private func saveProfile() {
        let name = newProfileName.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        do {
            try fm.createDirectoryIfNeeded(at: profilesDir)
            let data = try PropertyListSerialization.data(fromPropertyList: gp.currentDict, format: .xml, options: 0)
            try data.write(to: profilesDir.appendingPathComponent("\(name).plist"))
            newProfileName = ""
            refresh()
        } catch {
            print("(profiles) save failed: \(error)")
        }
    }

    private func applyProfile(_ name: String) {
        do {
            let data = try Data(contentsOf: profilesDir.appendingPathComponent("\(name).plist"))
            let plist = try PropertyListSerialization.propertyList(from: data, options: [], format: nil)
            guard let dict = plist as? [String: Any] else { return }
            gp.currentDict = dict
            try gp.apply()
            Alertinator.shared.alert(title: AppMsg.revertHeader, body: AppMsg.respring, actionLabel: "Respring", action: { respring() })
        } catch {
            print("(profiles) apply failed: \(error)")
            Alertinator.shared.alert(title: AppMsg.revertFailedHeader, body: AppMsg.applyFailed)
        }
    }

    private func deleteProfile(_ name: String) {
        try? fm.removeItem(at: profilesDir.appendingPathComponent("\(name).plist"))
        refresh()
    }
}
