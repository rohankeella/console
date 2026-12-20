# UniPlay Architecture

UniPlay separates low-latency real-time input transport from user/profile management.

## High-Level Data Flow

```mermaid
flowchart LR
    M["Mobile App (Flutter)"] -->|"UDP Binary Packets (26760)"| C["Communication (UdpServer + PacketCodec)"]
    C --> IE["InputEngine (Deadzone & Curves)"]
    IE --> GA["GamepadAdapter (IVirtualGamepad)"]
    GA --> DRV["Windows VHID / ViGEmBus Driver"]
    DRV --> OS["Windows Game / XInput"]
    C --> D["Diagnostics (Jitter & Loss Tracker)"]
    M <-->|"HTTPS REST (Users & Profiles)"| BE["Backend (FastAPI)"]
```

## Components

1. **Mobile (`mobile/`)**: Flutter client capturing touch gamepad controls, serializing `INPUT_STATE` frames, and receiving `HAPTIC_FEEDBACK`.
2. **Windows Receiver (`windows/`)**:
   - `Communication`: UDP listener & binary codec matching `protocol/packet-schema.md`.
   - `InputEngine`: Radial deadzones, sensitivity curves, and state diffing.
   - `GamepadAdapter`: Abstraction over ViGEmBus (`Nefarius.ViGEm.Client`) and custom VHID driver.
   - `Diagnostics`: Sequence gap detection, packet rate, and latency/jitter metrics.
   - `UniPlayReceiver`: Host service executable orchestrating the pipeline.
3. **Drivers (`drivers/windows-vhid/`)**: Driver descriptors, INF definitions, and build scripts for virtual HID exposure on Windows.
4. **Backend (`backend/`)**: FastAPI microservice managing user accounts (`users/`) and saved controller layout/sensitivity profiles (`profiles/`).
