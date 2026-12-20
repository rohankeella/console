import struct
import unittest

PACKET_MAGIC = 0x5550
PROTOCOL_VERSION = 1
TYPE_INPUT_STATE = 0x02
HEADER_FMT = ">HBBHH"
INPUT_PAYLOAD_FMT = ">IHhhhhBB"


def encode_input_packet(
    sequence: int,
    timestamp_ms: int,
    buttons: int,
    lx: int,
    ly: int,
    rx: int,
    ry: int,
    lt: int,
    rt: int,
) -> bytes:
    payload = struct.pack(INPUT_PAYLOAD_FMT, timestamp_ms, buttons, lx, ly, rx, ry, lt, rt)
    header = struct.pack(HEADER_FMT, PACKET_MAGIC, PROTOCOL_VERSION, TYPE_INPUT_STATE, sequence, len(payload))
    return header + payload


class ProtocolRoundtripTests(unittest.TestCase):
    def test_input_state_wire_layout_matches_schema(self) -> None:
        packet = encode_input_packet(
            sequence=42,
            timestamp_ms=123456,
            buttons=0x0021,
            lx=32767,
            ly=-32768,
            rx=0,
            ry=16384,
            lt=0,
            rt=255,
        )
        self.assertEqual(len(packet), 24)

        magic, version, pkt_type, seq, payload_len = struct.unpack(HEADER_FMT, packet[:8])
        self.assertEqual(magic, PACKET_MAGIC)
        self.assertEqual(version, PROTOCOL_VERSION)
        self.assertEqual(pkt_type, TYPE_INPUT_STATE)
        self.assertEqual(seq, 42)
        self.assertEqual(payload_len, 16)

        ts, buttons, lx, ly, rx, ry, lt, rt = struct.unpack(INPUT_PAYLOAD_FMT, packet[8:])
        self.assertEqual(ts, 123456)
        self.assertEqual(buttons, 0x0021)
        self.assertEqual((lx, ly, rx, ry), (32767, -32768, 0, 16384))
        self.assertEqual((lt, rt), (0, 255))


if __name__ == "__main__":
    unittest.main()
