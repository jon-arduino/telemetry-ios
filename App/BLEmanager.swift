//- Scans for your ESP32 by service UUID
//- Connects and discovers your telemetry characteristic
//- Subscribes to notifications
//- Decodes your binary TelemetryPacket
//- Exposes the latest packet via @Published for SwiftUI

import Foundation
import CoreBluetooth
import Combine

// MARK: - TelemetryPacket model matching your ESP32 struct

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
}

extension TelemetryPacket {
    init?(data: Data) {
        // Adjust this if your packet size changes
        // Double (8) * 2 + Float (4) * 7 + UInt8 (1) = 16 + 28 + 1 = 45
        guard data.count >= 45 else { return nil }

        var offset = 0

        func readDouble() -> Double {
            let value = data.withUnsafeBytes {
                $0.load(fromByteOffset: offset, as: Double.self)
            }
            offset += MemoryLayout<Double>.size
            return value
        }

        func readFloat() -> Float {
            let value = data.withUnsafeBytes {
                $0.load(fromByteOffset: offset, as: Float.self)
            }
            offset += MemoryLayout<Float>.size
            return value
        }

        lat     = readDouble()
        lng     = readDouble()
        alt     = readFloat()
        speed   = readFloat()
        course  = readFloat()
        vNorth  = readFloat()
        vEast   = readFloat()
        climb   = readFloat()
        sats    = data[offset]; offset += 1
        hdop    = readFloat()
    }

    static var empty: TelemetryPacket {
        TelemetryPacket(
            lat: 0,
            lng: 0,
            alt: 0,
            speed: 0,
            course: 0,
            vNorth: 0,
            vEast: 0,
            climb: 0,
            sats: 0,
            hdop: 0
        )
    }
}

// MARK: - BLEManager

final class BLEManager: NSObject, ObservableObject {

    // MARK: - Published state for SwiftUI

    @Published var isPoweredOn: Bool = false
    @Published var isScanning: Bool = false
    @Published var isConnected: Bool = false
    @Published var lastError: String? = nil
    @Published var packet: TelemetryPacket = .empty

    // MARK: - CoreBluetooth

    private var central: CBCentralManager!
    private var peripheral: CBPeripheral?
    private var telemetryCharacteristic: CBCharacteristic?

    // Replace these with your actual UUIDs
    // Service UUID should match your ESP32 telemetry service
    private let serviceUUID = CBUUID(string: "6E400001-B5A3-F393-E0A9-E50E24DCCA9E")
    // Characteristic UUID should match your telemetry characteristic
    private let telemetryUUID = CBUUID(string: "6E400003-B5A3-F393-E0A9-E50E24DCCA9E")

    // MARK: - Init

    override init() {
        super.init()
        central = CBCentralManager(delegate: self, queue: .main)
    }

    // MARK: - Public control

    func startScanning() {
        guard isPoweredOn else {
            lastError = "Bluetooth is not powered on"
            return
        }
        guard !isScanning else { return }

        isScanning = true
        lastError = nil

        central.scanForPeripherals(withServices: [serviceUUID],
                                   options: [CBCentralManagerScanOptionAllowDuplicatesKey: false])
    }

    func stopScanning() {
        guard isScanning else { return }
        central.stopScan()
        isScanning = false
    }

    func disconnect() {
        if let p = peripheral {
            central.cancelPeripheralConnection(p)
        }
    }
}

// MARK: - CBCentralManagerDelegate

extension BLEManager: CBCentralManagerDelegate {

    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            isPoweredOn = true
            lastError = nil
            // Optionally auto-start scanning
            startScanning()
        case .poweredOff:
            isPoweredOn = false
            isConnected = false
            isScanning = false
            lastError = "Bluetooth is powered off"
        case .resetting, .unauthorized, .unsupported, .unknown:
            isPoweredOn = false
            isConnected = false
            isScanning = false
            lastError = "Bluetooth unavailable: \(central.state.rawValue)"
        @unknown default:
            isPoweredOn = false
            isConnected = false
            isScanning = false
            lastError = "Unknown Bluetooth state"
        }
    }

    func centralManager(_ central: CBCentralManager,
                        didDiscover peripheral: CBPeripheral,
                        advertisementData: [String : Any],
                        rssi RSSI: NSNumber) {

        // For now, connect to the first peripheral advertising our service
        self.peripheral = peripheral
        self.peripheral?.delegate = self

        stopScanning()
        central.connect(peripheral, options: nil)
    }

    func centralManager(_ central: CBCentralManager,
                        didConnect peripheral: CBPeripheral) {
        isConnected = true
        lastError = nil

        peripheral.discoverServices([serviceUUID])
    }

    func centralManager(_ central: CBCentralManager,
                        didFailToConnect peripheral: CBPeripheral,
                        error: Error?) {
        isConnected = false
        lastError = "Failed to connect: \(error?.localizedDescription ?? "Unknown error")"
    }

    func centralManager(_ central: CBCentralManager,
                        didDisconnectPeripheral peripheral: CBPeripheral,
                        error: Error?) {
        isConnected = false
        telemetryCharacteristic = nil
        self.peripheral = nil

        if let error = error {
            lastError = "Disconnected: \(error.localizedDescription)"
        } else {
            lastError = "Disconnected"
        }

        // Optionally auto-reconnect
        startScanning()
    }
}

// MARK: - CBPeripheralDelegate

extension BLEManager: CBPeripheralDelegate {

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverServices error: Error?) {
        if let error = error {
            lastError = "Service discovery failed: \(error.localizedDescription)"
            return
        }

        guard let services = peripheral.services else { return }

        for service in services where service.uuid == serviceUUID {
            peripheral.discoverCharacteristics([telemetryUUID], for: service)
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didDiscoverCharacteristicsFor service: CBService,
                    error: Error?) {
        if let error = error {
            lastError = "Characteristic discovery failed: \(error.localizedDescription)"
            return
        }

        guard let characteristics = service.characteristics else { return }

        for characteristic in characteristics where characteristic.uuid == telemetryUUID {
            telemetryCharacteristic = characteristic
            peripheral.setNotifyValue(true, for: characteristic)
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateNotificationStateFor characteristic: CBCharacteristic,
                    error: Error?) {
        if let error = error {
            lastError = "Notification state error: \(error.localizedDescription)"
        }
    }

    func peripheral(_ peripheral: CBPeripheral,
                    didUpdateValueFor characteristic: CBCharacteristic,
                    error: Error?) {
        if let error = error {
            lastError = "Value update error: \(error.localizedDescription)"
            return
        }

        guard characteristic.uuid == telemetryUUID,
              let data = characteristic.value,
              let pkt = TelemetryPacket(data: data) else {
            return
        }

        // Push latest packet to SwiftUI
        DispatchQueue.main.async {
            self.packet = pkt
        }
    }
}