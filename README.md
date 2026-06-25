# GrowSync Control Center

A modern, responsive, and beautifully designed Flutter application to monitor and provision the GrowSync ESP32-C6 Smart Agriculture Controller via Bluetooth Low Energy (BLE).

## Features

- **Bluetooth LE Scanner:** Scan for and connect to nearby GrowSync controllers (with fallback logic using both platform and advertised names).
- **Real-Time Telemetry:** View current sensor readings broadcasted from the device, including:
  - Temperature (°C)
  - Humidity (%)
  - Water Pump State (On/Off toggle)
  - Active Wi-Fi Connection Status & SSID
- **Scheduled Irrigation Manager:** Setup and monitor automated watering plans.
  - Set pump duration (Hours and Minutes).
  - Set rest interval timers between active cycles.
  - Apply startup delay offsets.
  - Define loop repetition limits.
  - Dynamically preview upcoming timelines calculated from local system time.
  - Auto-resume tracking when the device undergoes power cycles.
- **Asynchronous Wi-Fi Scanner & Provisioning:** Connect to the device, trigger remote RF scans, select from matching targets, and securely configure credentials over BLE.
- **Factory Reset Hook:** Clear configuration settings and reboot the ESP32 to AP provisioning mode with one tap.
- **Upcoming Expansions Dashboard:** Built-in beautiful placeholders for soon-to-come sensors:
  - Soil Moisture (%)
  - pH Level
  - Soil NPK (Nitrogen, Phosphorus, Potassium)
- **Responsive Layout:** Premium, slate-grey dark theme built on dynamic adaptive sizing.

## Architecture

The app uses standard BLE communication patterns:
- **Service UUID:** `4fafc201-1fb5-459e-8fcc-c5c9c331914b`
- **Telemetry Characteristic:** `beb5483e-36e1-4688-b7f5-ea07361b26a8` (Read/Notify)
- **Control Characteristic:** `beb5483e-36e1-4688-b7f5-ea07361b26a9` (Write)

## Prerequisites

- **Flutter SDK:** Ensure you have Flutter version 3.19 or higher installed.
- **Platform Specifics:**
  - **Android:** Min SDK version is configured to `21`. Requires Bluetooth Scanning & Connection permissions.

## Getting Started

1. Clone or navigate to the project directory.
2. Install the dependencies:
   ```bash
   flutter pub get
   ```
3. Run the application on an emulator or a physical device:
   ```bash
   flutter run
   ```

## Dependencies

- [flutter_blue_plus](https://pub.dev/packages/flutter_blue_plus) - Bluetooth Low Energy interface
- [google_fonts](https://pub.dev/packages/google_fonts) - Outfit custom typography

