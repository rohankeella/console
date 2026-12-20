# UniPlay Wire Protocol — Packet Schema (v1)

UniPlay uses a compact, fixed-endian binary protocol over UDP (default port `26760`) for low-latency input frames and optional WebSocket/TCP for reliable control messages.

All multi-byte integers are encoded in **big-endian (network byte order)**.

## Common Header (8 bytes)

| Offset | Size | Field        | Type     | Description |
|-------:|-----:|--------------|----------|-------------|
| 0      | 2    | `magic`      | `uint16` | Constant `0x5550` (`"UP"`) |
| 2      | 1    | `version`    | `uint8`  | Protocol version (`0x01`) |
| 3      | 1    | `type`       | `uint8`  | Packet type ID |
| 4      | 2    | `sequence`   | `uint16` | Monotonic wrapping sequence counter |
| 6      | 2    | `payloadLen` | `uint16` | Payload length in bytes |

## Packet Types

| Type ID | Name              | Direction        | Payload Size |
|--------:|-------------------|------------------|-------------:|
| `0x01`  | `HEARTBEAT`       | Bidirectional    | 8 bytes      |
| `0x02`  | `INPUT_STATE`     | Mobile -> PC     | 16 bytes     |
| `0x03`  | `HANDSHAKE`       | Bidirectional    | 4+ bytes     |
| `0x04`  | `HAPTIC_FEEDBACK` | PC -> Mobile     | 4 bytes      |
| `0x05`  | `ACK`             | Bidirectional    | 2 bytes      |

## `INPUT_STATE` Payload (`0x02`, 16 bytes -> 24 bytes total packet)

| Offset (Payload) | Size | Field         | Type     | Range / Semantics |
|-----------------:|-----:|---------------|----------|-------------------|
| 0                | 4    | `timestampMs` | `uint32` | Client monotonic timestamp (ms) |
| 4                | 2    | `buttons`     | `uint16` | Digital button bitmask (see `input-mapping.md`) |
| 6                | 2    | `leftStickX`  | `int16`  | `[-32768, 32767]` |
| 8                | 2    | `leftStickY`  | `int16`  | `[-32768, 32767]` |
| 10               | 2    | `rightStickX` | `int16`  | `[-32768, 32767]` |
| 12               | 2    | `rightStickY` | `int16`  | `[-32768, 32767]` |
| 14               | 1    | `leftTrigger` | `uint8`  | `[0, 255]` |
| 15               | 1    | `rightTrigger`| `uint8`  | `[0, 255]` |

## `HEARTBEAT` Payload (`0x01`, 8 bytes)

| Offset | Size | Field        | Type     | Description |
|-------:|-----:|--------------|----------|-------------|
| 0      | 4    | `clientTime` | `uint32` | Sender monotonic ms |
| 4      | 4    | `sessionId`  | `uint32` | Assigned session token |

## `HAPTIC_FEEDBACK` Payload (`0x04`, 4 bytes)

| Offset | Size | Field         | Type     | Description |
|-------:|-----:|---------------|----------|-------------|
| 0      | 1    | `lowFreq`     | `uint8`  | Heavy rumble motor `[0, 255]` |
| 1      | 1    | `highFreq`    | `uint8`  | Light rumble motor `[0, 255]` |
| 2      | 2    | `durationMs`  | `uint16` | Rumble duration in ms |
