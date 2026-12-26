//
//  DeviceInfoView.swift
//  Cardboard
//

import SwiftUI
import UIKit

struct DeviceInfoView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Device") {
                    infoRow("Name", UIDevice.current.name)
                    infoRow("Model", UIDevice.current.model)
                    infoRow("Machine", machineName())
                    infoRow("System", UIDevice.current.systemVersion)
                    infoRow("Build", buildNumber())
                }
                Section("Hardware") {
                    infoRow("Idiom", UIDevice.current.userInterfaceIdiom == .pad ? "iPad" : "iPhone")
                    infoRow("Multitasking", UIDevice.current.isMultitaskingSupported ? "Yes" : "No")
                }
                Section("Process") {
                    infoRow("Processors", "\(ProcessInfo.processInfo.processorCount)")
                    infoRow("Active", "\(ProcessInfo.processInfo.activeProcessorCount)")
                    infoRow("Physical Memory", ByteCountFormatter.string(fromByteCount: Int64(ProcessInfo.processInfo.physicalMemory), countStyle: .file))
                }
                Section("Thermal") {
                    infoRow("State", thermalStateString(ProcessInfo.processInfo.thermalState))
                }
            }
            .navigationTitle("Device Info")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func infoRow(_ key: String, _ value: String) -> some View {
        HStack {
            Text(key)
            Spacer()
            Text(value).foregroundStyle(.secondary).font(.caption)
        }
    }

    private func thermalStateString(_ s: ProcessInfo.ThermalState) -> String {
        switch s {
        case .nominal: return "Nominal"
        case .fair: return "Fair"
        case .serious: return "Serious"
        case .critical: return "Critical"
        @unknown default: return "Unknown"
        }
    }
}
