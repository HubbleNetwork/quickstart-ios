import SwiftUI
import HubbleGatewaySDK

/// Live list of BLE peripherals the SDK has surfaced via `ScanListener`.
/// One row per device (keyed on `serviceData` — the peripheral
/// identifier rotates), carrying rolling RSSI and last-seen. Sightings
/// arrive faster than a list should re-render, so ``GatewayController``
/// folds them into an index and republishes this array once per 500 ms
/// window — a row is at most that far behind the radio (in the
/// background it is not republished, and catches up on return). The "Clear
/// list" button empties the local list only — the SDK's persistent scan
/// buffer is untouched, and the next sighting repopulates the list.
struct BleDevicesSection: View {
    let devices: [DiscoveredDevice]
    let onClear: () -> Void

    var body: some View {
        if devices.isEmpty {
            Text("No advertisements seen yet. Start the gateway and wait for a beacon in range.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        } else {
            ForEach(devices) { device in
                DeviceRow(device: device)
            }
            Button(role: .destructive, action: onClear) {
                Label("Clear list", systemImage: "trash")
            }
        }
    }
}

private struct DeviceRow: View {
    let device: DiscoveredDevice

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(device.serviceData.map { String(format: "%02X", $0) }.joined())
                .font(.system(.footnote, design: .monospaced))
                .lineLimit(2)
                .truncationMode(.middle)

            Text("\(device.lastRSSI) dBm")
                .font(.system(.footnote, design: .monospaced))
                .foregroundStyle(.secondary)

            HStack(spacing: 12) {
                Label(device.lastServiceUUID, systemImage: "antenna.radiowaves.left.and.right")
                Text("\(device.serviceData.count) B")
            }
            .font(.footnote)
            .foregroundStyle(.secondary)

            Text("Last seen at \(Self.timeFormatter.string(from: device.lastSeen))")
                .font(.footnote)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 2)
    }

    private static let timeFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()
}
