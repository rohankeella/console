import json, pathlib
from aiohttp import web, WSMsgType
import vgamepad as vg

WEB = pathlib.Path(__file__).parent / "web"
pad = vg.VX360Gamepad()
B = vg.XUSB_BUTTON
BUTTONS = {
    "a": B.XUSB_GAMEPAD_A, "b": B.XUSB_GAMEPAD_B,
    "x": B.XUSB_GAMEPAD_X, "y": B.XUSB_GAMEPAD_Y,
    "lb": B.XUSB_GAMEPAD_LEFT_SHOULDER, "rb": B.XUSB_GAMEPAD_RIGHT_SHOULDER,
    "back": B.XUSB_GAMEPAD_BACK, "start": B.XUSB_GAMEPAD_START,
    "up": B.XUSB_GAMEPAD_DPAD_UP, "down": B.XUSB_GAMEPAD_DPAD_DOWN,
    "left": B.XUSB_GAMEPAD_DPAD_LEFT, "right": B.XUSB_GAMEPAD_DPAD_RIGHT,
}

def apply(s):
    pad.reset()
    for name in s.get("buttons", []):
        if name in BUTTONS:
            pad.press_button(button=BUTTONS[name])
    pad.left_trigger(value=255 if "lt" in s.get("buttons", []) else 0)
    pad.right_trigger(value=255 if "rt" in s.get("buttons", []) else 0)
    pad.left_joystick_float(*s.get("ls", [0, 0]))
    pad.right_joystick_float(*s.get("rs", [0, 0]))
    pad.update()

async def ws_handler(request):
    if request.headers.get("Origin") != "http://localhost:8000":
        return web.Response(status=403)
    ws = web.WebSocketResponse(heartbeat=5)
    await ws.prepare(request)
    print("Phone connected")
    try:
        async for msg in ws:
            if msg.type == WSMsgType.TEXT:
                apply(json.loads(msg.data))
    finally:
        apply({})  # release everything so nothing stays stuck
        print("Phone disconnected")
    return ws

async def index(request):
    return web.FileResponse(WEB / "index.html")

app = web.Application()
app.router.add_get("/ws", ws_handler)
app.router.add_get("/", index)
app.router.add_static("/", WEB)
web.run_app(app, host="127.0.0.1", port=8000)
