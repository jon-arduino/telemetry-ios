# RemoteDisplay Architecture

## Overview
**RemoteDisplay** is a lightweight system that mirrors drawing commands from an ESP32 (or similar MCU) to an iPhone app over BLE. The goal is **drop‑in compatibility** with existing hobbyist SPI display code: developers keep using their familiar display API while the library forwards the same drawing intent to a remote renderer on iOS.

## Goals
- **Zero friction for hobbyists**: minimal or no changes to existing display code.  
- **Portable command protocol**: small, versioned, and easy to implement on MCUs and in mobile apps.  
- **App Store friendly**: no hardware emulation, only high‑level drawing commands.  
- **Extensible**: support text, primitives, simple widgets, and future higher‑level UI elements.  
- **Efficient**: small BLE packets, optional batching, and fragmentation support for larger payloads.

---

## System Components
**ESP32 Side**
- **Display driver** (Adafruit GFX, TFT_eSPI, etc.) — unchanged.
- **RemoteDisplay wrapper library** — intercepts drawing calls and:
  - Forwards commands to the physical SPI display.
  - Encodes and sends compact drawing commands over BLE.
- **BLE service** exposing a telemetry/display characteristic for notifications.

**iPhone Side**
- **RemoteDisplay Viewer app** (SwiftUI + CoreGraphics):
  - Connects to the ESP32 BLE service.
  - Subscribes to notifications.
  - Decodes commands and renders them to a canvas.
  - Optional UI for scaling, orientation, and logging.

**Protocol and Transport**
- **Binary command protocol** (versioned) sent over BLE notifications.
- **Fragmentation and reassembly** for commands exceeding MTU.
- **Optional handshake** to negotiate capabilities (screen size, color depth, version).

---

## Data Flow
1. Application code calls display API (e.g., `tft.drawPixel`, `tft.print`).
2. RemoteDisplay wrapper executes the same call on the physical display.
3. Wrapper encodes an equivalent **RemoteDisplay command** and queues it for BLE transmission.
4. BLE peripheral sends notifications to the connected iPhone.
5. iPhone app decodes commands and renders them on a canvas in real time.
