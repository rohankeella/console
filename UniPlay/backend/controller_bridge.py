import asyncio
import contextlib
import socket
import struct
import time
from typing import Any

from fastapi import WebSocket, WebSocketDisconnect

PACKET_MAGIC = 0x5550
PROTOCOL_VERSION = 1
TYPE_HEARTBEAT = 0x01
TYPE_INPUT_STATE = 0x02
TYPE_ACK = 0x05

HEADER_FMT = ">HBBHH"
INPUT_PAYLOAD_FMT = ">IHhhhhBB"
HEARTBEAT_PAYLOAD_FMT = ">II"


def _clamp_int16(value: float) -> int:
    clamped = max(-1.0, min(1.0, float(value)))
    return round(clamped * 32767) if clamped >= 0 else round(clamped * 32768)


def _clamp_uint8(value: float) -> int:
    return round(max(0.0, min(1.0, float(value))) * 255)


def encode_input_state_packet(sequence: int, state: dict[str, Any], timestamp_ms: int) -> bytes:
    payload = struct.pack(
        INPUT_PAYLOAD_FMT,
        timestamp_ms & 0xFFFFFFFF,
        int(state.get("buttons", 0)) & 0xFFFF,
        _clamp_int16(state.get("lx", 0.0)),
        _clamp_int16(state.get("ly", 0.0)),
        _clamp_int16(state.get("rx", 0.0)),
        _clamp_int16(state.get("ry", 0.0)),
        _clamp_uint8(state.get("lt", 0.0)),
        _clamp_uint8(state.get("rt", 0.0)),
    )
    header = struct.pack(
        HEADER_FMT,
        PACKET_MAGIC,
        PROTOCOL_VERSION,
        TYPE_INPUT_STATE,
        sequence & 0xFFFF,
        len(payload),
    )
    return header + payload


def encode_heartbeat_packet(sequence: int, timestamp_ms: int, session_id: int = 1) -> bytes:
    payload = struct.pack(HEARTBEAT_PAYLOAD_FMT, timestamp_ms & 0xFFFFFFFF, session_id)
    header = struct.pack(
        HEADER_FMT,
        PACKET_MAGIC,
        PROTOCOL_VERSION,
        TYPE_HEARTBEAT,
        sequence & 0xFFFF,
        len(payload),
    )
    return header + payload


async def handle_controller_websocket(websocket: WebSocket) -> None:
    await websocket.accept()
    target_host = "127.0.0.1"
    target_port = 26760
    sequence = 0
    packets_sent = 0
    last_ack_time = 0.0
    start_monotonic = time.monotonic()

    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.setblocking(False)
    loop = asyncio.get_running_loop()

    async def send_heartbeat() -> None:
        nonlocal sequence
        ts = int((time.monotonic() - start_monotonic) * 1000)
        pkt = encode_heartbeat_packet(sequence, ts)
        sequence = (sequence + 1) & 0xFFFF
        with contextlib.suppress(OSError):
            await loop.sock_sendto(sock, pkt, (target_host, target_port))

    async def recv_loop() -> None:
        nonlocal last_ack_time
        while True:
            try:
                data, _ = await loop.sock_recvfrom(sock, 1024)
            except OSError:
                await asyncio.sleep(0.05)
                continue
            if len(data) >= 8:
                magic, ver, pkt_type, seq, _ = struct.unpack(HEADER_FMT, data[:8])
                if magic == PACKET_MAGIC and ver == PROTOCOL_VERSION and pkt_type == TYPE_ACK:
                    last_ack_time = time.monotonic()
                    await websocket.send_json(
                        {
                            "type": "status",
                            "connected": True,
                            "host": target_host,
                            "port": target_port,
                            "packets_sent": packets_sent,
                            "acked_seq": seq,
                        }
                    )

    async def heartbeat_loop() -> None:
        while True:
            await send_heartbeat()
            await asyncio.sleep(0.6)
            connected = (time.monotonic() - last_ack_time) < 2.0
            if not connected:
                await websocket.send_json(
                    {
                        "type": "status",
                        "connected": False,
                        "host": target_host,
                        "port": target_port,
                        "packets_sent": packets_sent,
                    }
                )
            await asyncio.sleep(1.4)

    recv_task = asyncio.create_task(recv_loop())
    hb_task = asyncio.create_task(heartbeat_loop())

    try:
        while True:
            msg = await websocket.receive_json()
            action = msg.get("action")
            if action == "connect":
                target_host = str(msg.get("host", "127.0.0.1")).strip() or "127.0.0.1"
                target_port = int(msg.get("port", 26760))
                last_ack_time = 0.0
                await send_heartbeat()
            elif action == "input":
                ts = int((time.monotonic() - start_monotonic) * 1000)
                pkt = encode_input_state_packet(sequence, msg, ts)
                sequence = (sequence + 1) & 0xFFFF
                packets_sent += 1
                with contextlib.suppress(OSError):
                    await loop.sock_sendto(sock, pkt, (target_host, target_port))
                await websocket.send_json(
                    {
                        "type": "telemetry",
                        "connected": (time.monotonic() - last_ack_time) < 2.0,
                        "packets_sent": packets_sent,
                        "last_hex": pkt.hex(" "),
                    }
                )
    except WebSocketDisconnect:
        pass
    finally:
        recv_task.cancel()
        hb_task.cancel()
        with contextlib.suppress(asyncio.CancelledError):
            await recv_task
            await hb_task
        sock.close()
