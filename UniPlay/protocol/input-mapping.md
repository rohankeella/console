# UniPlay Input Mapping Specification

This document defines how mobile touch/sensor inputs map to `INPUT_STATE` fields and Windows virtual gamepad outputs (XInput / HID).

## Digital Button Bitmask (`uint16 buttons`)

| Bit | Mask     | UniPlay Symbol | XInput Equivalent      |
|----:|----------|----------------|------------------------|
| 0   | `0x0001` | `A`            | `XUSB_GAMEPAD_A`       |
| 1   | `0x0002` | `B`            | `XUSB_GAMEPAD_B`       |
| 2   | `0x0004` | `X`            | `XUSB_GAMEPAD_X`       |
| 3   | `0x0008` | `Y`            | `XUSB_GAMEPAD_Y`       |
| 4   | `0x0010` | `LB`           | `XUSB_GAMEPAD_LEFT_SHOULDER` |
| 5   | `0x0020` | `RB`           | `XUSB_GAMEPAD_RIGHT_SHOULDER` |
| 6   | `0x0040` | `BACK`         | `XUSB_GAMEPAD_BACK`    |
| 7   | `0x0080` | `START`        | `XUSB_GAMEPAD_START`   |
| 8   | `0x0100` | `LS`           | `XUSB_GAMEPAD_LEFT_THUMB` |
| 9   | `0x0200` | `RS`           | `XUSB_GAMEPAD_RIGHT_THUMB` |
| 10  | `0x0400` | `DPAD_UP`      | `XUSB_GAMEPAD_DPAD_UP` |
| 11  | `0x0800` | `DPAD_DOWN`    | `XUSB_GAMEPAD_DPAD_DOWN` |
| 12  | `0x1000` | `DPAD_LEFT`    | `XUSB_GAMEPAD_DPAD_LEFT` |
| 13  | `0x2000` | `DPAD_RIGHT`   | `XUSB_GAMEPAD_DPAD_RIGHT` |
| 14  | `0x4000` | `GUIDE`        | `XUSB_GAMEPAD_GUIDE`   |
| 15  | `0x8000` | `RESERVED`     | Reserved (`0`)         |

## Analog Axes Normalization

- **Normalized Mobile Range**: Sticks are sampled in `[-1.0, 1.0]` (`+X` right, `+Y` up).
- **Wire Encoding (`int16`)**:
  - `value >= 0`: `round(value * 32767)`
  - `value < 0`: `round(value * 32768)`
- **Triggers (`uint8`)**:
  - Normalized `[0.0, 1.0]` -> `round(value * 255)`

## Deadzone & Sensitivity Curves

1. Radial deadzone applied in `InputEngine` (default `0.08` / 8%).
2. Rescaled outer edge so `[deadzone, 1.0]` maps smoothly to `[0.0, 1.0]`.
3. Optional response curve (`linear`, `exponential`, `custom`) configured per profile via `backend/profiles/`.
