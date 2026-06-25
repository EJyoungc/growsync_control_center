# Changelog

All notable changes to the GrowSync Control Center project will be documented in this file.

## [1.1.0] - 2026-06-23

### Added
- **Scheduled Irrigation Manager:** New UI section with duration configuration (Hours/Minutes), rest intervals, start delay, maximum cycle loops count, and current local-time timeline calculation.
- **Asynchronous Wi-Fi Scanner:** Added scan request over BLE and dynamic list selector inside the Wi-Fi Provisioning Dialog.
- **Dedicated Bluetooth Connect & Submit Icons:** Added prominent icon buttons and action labels for initiating Bluetooth connection and submitting form payloads.
- **Wi-Fi Reset to AP Mode Action:** Added button to trigger remote device resets.

### Fixed
- **Semantics Assertion Crash:** Wrapped scan lists inside constrained sizing bounds to prevent nested list viewport constraints crashing standard Dialog layout.
- **Defunct State Memory Leaks:** Added `mounted` checks before executing deferred stream `setState()` calls.

## [1.0.0] - 2026-06-14

### Added
- **Initial Release** of the GrowSync Control Center Flutter app.
- **BLE Scanner Screen** with target filter for GrowSync devices.
- **Device Dashboard** with live telemetry display for Temperature and Humidity.
- **Water Pump Switch** interactive controller sending command updates.
- **Wi-Fi Provisioning Form** to remotely update SSID and Password config.
- **Factory Reset Hook** to clear credentials and reboot the ESP32.
- **Placeholder UI Cards** for NPK, pH, and Water Moisture sensors.
- **Responsive Layout** supporting landscape, mobile, and desktop sizes.
