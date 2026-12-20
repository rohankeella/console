# UniPlay Roadmap

## Phase 1 — Core Protocol & Pipeline Foundation
- [x] Define binary `packet-schema.md` and `input-mapping.md`
- [x] Scaffold Flutter mobile client, .NET 8 Windows receiver, FastAPI backend, and CI/CD workflows
- [ ] Verify end-to-end UDP packet roundtrip between Flutter emulator and `UniPlayReceiver`

## Phase 2 — Virtual Gamepad & Driver Integration
- [ ] Wire `Nefarius.ViGEm.Client` inside `GamepadAdapter`
- [ ] Validate XInput detection in Windows (`joy.cpl`)
- [ ] Implement `HAPTIC_FEEDBACK` return path from PC to mobile vibration

## Phase 3 — Mobile UX & Discovery
- [ ] Add mDNS/UDP broadcast discovery so mobile auto-discovers PC receivers on LAN
- [ ] Implement customizable button layouts and gyro-to-right-stick steering
- [ ] Add USB ADB reverse-tethering mode for sub-5ms wired latency

## Phase 4 — Cloud Profiles & Multi-Controller
- [ ] Connect mobile & Windows receiver to `backend/` for profile sync
- [ ] Support up to 4 simultaneous virtual controllers in `UniPlayReceiver`
- [ ] Package Windows installer + signed `windows-vhid` driver
