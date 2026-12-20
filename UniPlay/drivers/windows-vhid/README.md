# Windows Virtual HID Driver (`windows-vhid`)

UniPlay supports two virtual controller driver modes on Windows:

1. **ViGEmBus User-Mode Integration (Default / Recommended)**
   - Uses [ViGEmBus](https://github.com/nefarius/ViGEmBus) kernel bus driver via `GamepadAdapter`.
   - Zero custom kernel signing required for standard Windows 10/11 gaming.

2. **Custom KMDF Virtual HID Minidriver (`uniplay_vhid`)**
   - Starter HID report descriptor (`vhid_report_descriptor.h`) and INF (`uniplay_vhid.inf`) for custom HID/VHF-based device emulation.
   - Built with Windows Driver Kit (WDK 10/11) via `build.ps1`.
