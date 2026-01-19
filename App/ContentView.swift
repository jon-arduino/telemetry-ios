import SwiftUI

struct ContentView: View {
    @StateObject private var ble = BLEManager()

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle()
                    .fill(ble.isConnected ? Color.green : Color.gray)
                    .frame(width: 12, height: 12)
                Text(ble.isConnected ? "Connected" : "Not Connected")
                    .font(.headline)
            }

            Group {
                Text("Lat: \(ble.packet.lat, specifier: "%.6f")")
                Text("Lng: \(ble.packet.lng, specifier: "%.6f")")
                Text("Alt: \(ble.packet.alt, specifier: "%.1f") m")
                Text("Speed: \(ble.packet.speed, specifier: "%.1f") m/s")
                Text("Course: \(ble.packet.course, specifier: "%.1f")°")
                Text("Climb: \(ble.packet.climb, specifier: "%.2f") m/s")
                Text("Sats: \(ble.packet.sats)")
                Text("HDOP: \(ble.packet.hdop, specifier: "%.2f")")
            }
            .font(.system(size: 16, weight: .regular, design: .monospaced))

            Spacer()
        }
        .padding()
        .onAppear { /* BLEManager auto-starts scanning on power on */ }
    }
}