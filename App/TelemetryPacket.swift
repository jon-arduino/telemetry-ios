import Foundation

// Matches the ESP32 telemetry binary layout
struct TelemetryPacket {
    var lat: Double
    var lng: Double
    var alt: Float
    var speed: Float
    var course: Float
    var vNorth: Float
    var vEast: Float
    var climb: Float
    var sats: UInt8
    var hdop: Float

    init?(data: Data) {
        // Adjust expected length to match your ESP32 packet
        let expected = 8 + 8 + 4*7 + 1 // 16 + 28 + 1 = 45
        guard data.count >= expected else { return nil }
        var offset = 0

        func readDouble() -> Double {
            let value = data.withUnsafeBytes { $0.load(fromByteOffset: offset, as: Double.self) }
            offset += MemoryLayout<Double>.size
            return value
        }

        func readFloat() -> Float {
            let value = data.withUnsafeBytes { $0.load(fromByteOffset: offset, as: Float.self) }
            offset += MemoryLayout<Float>.size
            return value
        }

        lat = readDouble()
        lng = readDouble()
        alt = readFloat()
        speed = readFloat()
        course = readFloat()
        vNorth = readFloat()
        vEast = readFloat()
        climb = readFloat()
        sats = data[offset]; offset += 1
        hdop = readFloat()
    }

    static var empty: TelemetryPacket {
        TelemetryPacket(lat: 0, lng: 0, alt: 0, speed: 0, course: 0, vNorth: 0, vEast: 0, climb: 0, sats: 0, hdop: 0)
    }
}