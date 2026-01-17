import SwiftUI

struct ContentView: View {
    @StateObject var ble = BLEManager()

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(ble.isConnected ? "Connected" : "Scanning / Not Connected")
                .font(.headline)

            Text("Lat: \(ble.packet.lat)")
            Text("Lng: \(ble.packet.lng)")
            Text("Alt: \(ble.packet.alt)")
            Text("Speed: \(ble.packet.speed)")
            Text("Course: \(ble.packet.course)")
            Text("Climb: \(ble.packet.climb)")
            Text("Sats: \(ble.packet.sats)")
            Text("HDOP: \(ble.packet.hdop)")
        }
        .padding()
    }
}