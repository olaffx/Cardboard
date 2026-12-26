//
//  ContentView.swift
//  Cardboard
//
//  Created by lunginspector on 8/14/26.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var mgr: CardboardManager
    @State private var showSettings = false
    @State private var showPreflight = false
    @State private var showCrashRecovery = false
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @AppStorage("autoApplyOnLaunch") private var autoApplyOnLaunch = false
    @State private var showOnboarding = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    LogView()
                        .modifier(TerminalPlatter())
                } header: {
                    HeaderLabel("Logs", symbol: "apple.terminal")
                } footer: {
                    Text("Active exploit: \(preferredExploit()). Made with love by bearbeing.\nJoin our [Discord!](https://jailbreak.party/discord)")
                }
                
                Section {
                    Button("Respring") {
                        respring()
                    }
                } header: {
                    HeaderLabel("Actions", symbol: "gear")
                }
            }
            .navigationTitle("Cardboard")
            .listStyle(.insetGrouped)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showSettings = true
                    } label: {
                        Label("Settings", systemImage: "gear")
                            .labelStyle(.iconOnly)
                    }
                }
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
            .sheet(isPresented: $showOnboarding) {
                OnboardingView()
            }
            .alert("Crash Recovery", isPresented: $showCrashRecovery) {
                Button("Revert All", role: .destructive) {
                    do { try GPStore.shared.revert() } catch {}
                    try? fm.removeItem(at: AppURL.backups.appendingPathComponent(".applying"))
                }
                Button("Dismiss", role: .cancel) {
                    try? fm.removeItem(at: AppURL.backups.appendingPathComponent(".applying"))
                }
            } message: {
                Text("A previous tweak application may not have completed. Would you like to revert all tweaks?")
            }
            .onAppear {
                UserDefaults.standard.set(preferredExploit(), forKey: "activeExploit")
                if !hasOnboarded { showOnboarding = true }
                if autoApplyOnLaunch {
                    do { try GPStore.shared.apply() } catch { print("(autoapply) gp failed: \(error)") }
                }
                let marker = AppURL.backups.appendingPathComponent(".applying")
                if fm.fileExists(atPath: marker.path) { showCrashRecovery = true }
                let pb = UserDefaults.standard.string(forKey: "pbContainerHash") ?? ""
                let mp = UserDefaults.standard.string(forKey: "mpContainerHash") ?? ""
                if pb.isEmpty || mp.isEmpty {
                    showPreflight = true
                }
            }
            .alert("Installation Check", isPresented: $showPreflight) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("One or more tweak containers were not detected. Some tweaks may be unavailable. Make sure Cardboard is sideloaded with an Apple ID and App Groups enabled.")
            }
        }
    }
}

#Preview {
    ContentView()
}
