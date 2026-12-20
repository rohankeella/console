# UniPlay

UniPlay turns a mobile device into a low-latency virtual game controller for Windows PCs over local Wi-Fi / USB, backed by a modular Windows receiver, virtual HID/gamepad driver layer, and cloud profile backend.

## Repository Structure

```text
UniPlay/
├── .github/workflows/   # CI/CD pipelines for mobile, windows, drivers, backend, and tests
├── mobile/              # Flutter mobile controller client (Android / iOS)
├── windows/             # .NET 8 Windows receiver solution & diagnostics
├── protocol/            # Wire packet schema and controller input mapping specs
├── drivers/             # Windows virtual HID driver (ViGEmBus integration & KMDF VHID)
├── backend/             # FastAPI service for users and controller profiles
├── tests/               # Mobile, receiver, and cross-component integration tests
└── documentation/       # Architecture, setup guide, and project roadmap
```

## Quick Links

- [Architecture](documentation/architecture.md)
- [Setup Guide](documentation/setup.md)
- [Roadmap](documentation/roadmap.md)
- [Packet Schema](protocol/packet-schema.md)
- [Input Mapping](protocol/input-mapping.md)
