# UniPlay Developer Setup

## Prerequisites

| Component | Required Tooling |
|-----------|------------------|
| `mobile/` | Flutter SDK 3.24+ / Dart 3.5+, Android SDK (API 34) |
| `windows/` | .NET 8 SDK (`8.0.x`), Windows 10/11 |
| `drivers/` | ViGEmBus driver (runtime) and/or Windows Driver Kit (WDK 10/11) |
| `backend/` | Python 3.11+, `pip` or `uv` |

## 1. Windows Receiver

```powershell
cd windows
dotnet restore
dotnet build --configuration Release
dotnet run --project UniPlayReceiver
```

Run receiver tests:

```powershell
dotnet test tests/receiver/UniPlay.Receiver.Tests.csproj
```

## 2. Mobile Client (Flutter) — Wi-Fi or USB Cable

```powershell
cd mobile
flutter pub get
flutter analyze
flutter test ../tests/mobile
flutter run
```

### Connect Phone to PC via USB Cable
1. **Option A — USB Cable (ADB TCP, lowest latency, no Wi-Fi needed)**:
   - Enable **Developer Options -> USB Debugging** on your Android phone and plug in the USB cable.
   - Run `powershell -ExecutionPolicy Bypass -File UniPlay\connect_usb.ps1` (runs `adb reverse tcp:26760 tcp:26760`).
   - Start `UniPlayReceiver` on Windows, open **UniPlay** on your phone, select **USB Cable (ADB)** (`127.0.0.1:26760`), and tap **Connect**.
2. **Option B — Android USB Tethering (UDP, no ADB needed)**:
   - Enable **USB Tethering** in your phone's network settings.
   - Run `ipconfig` on Windows to find the USB network IPv4 address, select **Wi-Fi / Tether (UDP)** in **UniPlay**, enter that IP, and tap **Connect**.

## 3. Backend API (FastAPI)

```powershell
cd backend
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt
uvicorn main:app --reload --port 8000
```

## 4. Integration Tests

```powershell
python -m pytest tests/integration
```
