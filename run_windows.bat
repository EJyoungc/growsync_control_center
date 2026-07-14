@echo off
REM Keys are loaded from assets\config\api_keys.json
REM Do NOT use --dart-define=KEYVALUE without NAME=
cd /d "%~dp0"
flutter run -d windows
