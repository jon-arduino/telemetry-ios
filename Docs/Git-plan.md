
---

### Initial Git branches and M0 checklist

#### Suggested branch names
- **main** — stable production branch.  
- **dev** — integration branch for ongoing work.  
- **feature/esp32-remote-display** — implement RemoteDisplay wrapper for ESP32.  
- **feature/ios-viewer** — initial SwiftUI viewer app.  
- **feature/protocol-spec** — finalize protocol and examples.  
- **chore/docs** — documentation and examples.

---

#### M0 Implementation Checklist
**Goal**: produce a minimal end‑to‑end demo: ESP32 sends basic commands, iPhone app renders them.

1. **Repo and branches**
   - Create `telemetry-ios-remote-display` repo.
   - Push `main` and create `dev` branch.
   - Create `feature/protocol-spec` and `chore/docs`.

2. **Spec and docs**
   - Add `docs/architecture.md` (use content above).
   - Add `specs/protocol.md` (use content above).
   - Commit to `chore/docs`.

3. **ESP32 library (M0 minimal)**
   - Create `RemoteDisplay.h/.cpp` with:
     - `begin()` to init BLE.
     - `sendDrawPixel(x,y,color)` command.
     - `sendDrawText(x,y,color,size,text)` command.
     - Simple queue and rate limiter (e.g., 20 notifications/sec).
   - Implement wrapper for one display library (Adafruit ST7735).
   - Example sketch that draws text and a few pixels periodically.
   - Commit to `feature/esp32-remote-display`.

4. **iOS viewer (M0 minimal)**
   - Create Xcode SwiftUI project skeleton on Mac.
   - Add `BLEManager.swift` (use earlier full BLE manager).
   - Implement minimal renderer that supports:
     - DRAW_PIXEL
     - DRAW_TEXT
     - FILL_SCREEN
   - Render on a `Canvas` or `UIView` for pixel drawing.
   - Commit to `feature/ios-viewer`.

5. **Integration test**
   - Flash ESP32 with M0 sketch.
   - Build and run iOS app on device.
   - Verify BLE connection and that pixel/text commands appear on phone.
   - Log packet timing and any dropped frames.

6. **Polish**
   - Add handshake support and screen size negotiation.
   - Add simple batching support.
   - Add README with quick start and example wiring.

7. **Release prep**
   - Merge `feature/*` into `dev` after review.
   - Tag a v0.1.0 on `main` when stable demo is verified.

---

If you want, I will:
- produce ready‑to‑paste files for `docs/architecture.md` and `specs/protocol.md` (exact text above formatted for commit),  
- scaffold the minimal `RemoteDisplay.h/.cpp` and an example ESP32 sketch, and  
- generate the initial Xcode project file templates and Swift files to drop into `feature/ios-viewer`.

Tell me which of those artifacts you want me to generate next and I’ll produce them ready to paste into your repo.