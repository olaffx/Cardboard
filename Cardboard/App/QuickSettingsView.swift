//
//  QuickSettingsView.swift
//  Cardboard
//

import SwiftUI

struct QuickSettingsView: View {
    @AppStorage("soundEffects") var soundEffects = true
    @AppStorage("hapticsEnabled") var hapticsEnabled = true
    @AppStorage("classicUI") var classicUI = true
    @AppStorage("autoRespring") var autoRespring = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Feedback") {
                    Toggle("Sound Effects", isOn: $soundEffects)
                    Toggle("Haptics", isOn: $hapticsEnabled)
                }
                Section("UI") {
                    Toggle("Classic (non-glass) UI", isOn: $classicUI)
                }
                Section("Behavior") {
                    Toggle("Auto-Respring", isOn: $autoRespring)
                }
            }
            .navigationTitle("Quick Settings")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
