# GrowSync Control Center

A cross-platform Flutter farm platform with Cultiveq-style glassmorphism UI — cultivation hubs, growth stats, weather insights, plant scan results — plus real GrowSync ESP32-C6 controller control over BLE and MQTT.

## Features

### Farm platform (demo data)
- **Cultivation Hub** — glass hub cards with area and activity tags
- **Growth / Stats** — total land, worker mix, crop progress rings, today activities
- **Crop Overview** — weather analysis charts, AI weather insights, growth rate, health timeline
- **Plant Scan** — scan result overlay, bug/bacterial detection cards, AI CTA
- **Responsive shell** — floating glass nav; multi-column desktop layout

### Hardware controllers (real)
- **Bluetooth LE** — scan/connect GrowSync controllers, live temp/humidity/pump, irrigation schedule, Wi-Fi provisioning
- **MQTT Cloud** — HiveMQ remote telemetry and pump control

## Architecture

```
lib/
  theme/ widgets/glass/ widgets/charts/ widgets/responsive/
  data/models data/demo data/repositories
  features/splash shell hubs stats crop_overview scan menu devices
```

BLE protocol (unchanged):
- **Service UUID:** `4fafc201-1fb5-459e-8fcc-c5c9c331914b`
- **Telemetry:** `beb5483e-36e1-4688-b7f5-ea07361b26a8`
- **Control:** `beb5483e-36e1-4688-b7f5-ea07361b26a9`

## Prerequisites

- Flutter SDK 3.19+
- Android min SDK 21 (Bluetooth permissions)

## Live data APIs (free)

Configure keys in **Menu → API Settings** (or `assets/config/api_keys.json`, or `--dart-define`):

| Feature | API | Key |
|---------|-----|-----|
| Weather charts & insights | [OpenWeather](https://openweathermap.org/) Current + 5-day forecast | Free key required |
| Growth estimates | [Open-Meteo](https://open-meteo.com/) | No key |
| Location label | [Nominatim OSM](https://nominatim.org/) | No key |
| Plant leaf scan | [PlantNet](https://my.plantnet.org/) | Free key required |

Example (note: each define must be `NAME=value`):

```bash
flutter run -d windows --dart-define=OPENWEATHER_API_KEY=your_key --dart-define=PLANTNET_API_KEY=your_key
```

RapidAPI OpenWeather keys (containing `msh`) are also supported automatically.
Or paste keys in **Menu → API Settings** / `assets/config/api_keys.json`.

## Dependencies

- `flutter_blue_plus` — BLE on Android, iOS, macOS, Linux, and Windows (patched WinRT plugin for VS2019)
- `mqtt_client` — cloud control
- `fl_chart` — weather & growth charts
- `lucide_icons` — thin-stroke icons
- `google_fonts` — Outfit typography
