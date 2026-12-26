//
//  BatteryInfoView.swift
//  Cardboard
//

import SwiftUI
import UIKit

struct BatteryInfoView: View {
    @State private var level: Float = 0
    @State private var state: UIDevice.BatteryState = .unknown
    @State private var thermal: ProcessInfo.ThermalState = .nominal

    var body: some View {
        NavigationStack {
            List {
                Section("Battery") {
                    HStack { Text("Level"); Spacer(); Text("\(Int(level * 100))%").foregroundStyle(.secondary) }
                    HStack { Text("State"); Spacer(); Text(stateString(state)).foregroundStyle(.secondary) }
                }
                Section("Thermal") {
                    HStack { Text("State"); Spacer(); Text(thermalString(thermal)).foregroundStyle(.secondary) }
                }
                Section {
                    Button("Refresh") { refresh() }
                }
            }
            .navigationTitle("Battery & Thermal")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear { refresh() }
        }
    }

    private func refresh() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        level = UIDevice.current.batteryLevel
        state = UIDevice.current.batteryState
        thermal = ProcessInfo.processInfo.thermalState
    }

    private func stateString(_ s: UIDevice.BatteryState) -> String {
        switch s {
        case .unknown: return "Unknown"
        case .unplugged: return "Unplugged"
        case .charging: return "Charging"
        case .full: return "Full"
        @unknown default: return "Unknown"
        }
    }

    private func thermalString(_ s: ProcessInfo.ThermalState) -> String {
        switch s {
        case .nominal: return "Nominal"
        case .fair: return "Fair"
        case .serious: return "Serious"
        case .critical: return "Critical"
        @unknown default: return "Unknown"
        }
    }
}
