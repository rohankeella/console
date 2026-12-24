import asyncio, json, pathlib, socket
from aiohttp import web, WSMsgType
import vgamepad as vg

WEB = pathlib.Path(__file__).parent / "web"
PORT = 8000
MAX_PLAYERS = 4  # Windows supports up to 4 Xbox controllers

B = vg.XUSB_BUTTON
BUTTONS = {
    "a": B.XUSB_GAMEPAD_A, "b": B.XUSB_GAMEPAD_B,
    "x": B.XUSB_GAMEPAD_X, "y": B.XUSB_GAMEPAD_Y,
    "lb": B.XUSB_GAMEPAD_LEFT_SHOULDER, "rb": B.XUSB_GAMEPAD_RIGHT_SHOULDER,
    "back": B.XUSB_GAMEPAD_BACK, "start": B.XUSB_GAMEPAD_START,
    "l3": B.XUSB_GAMEPAD_LEFT_THUMB, "r3": B.XUSB_GAMEPAD_RIGHT_THUMB,
    "up": B.XUSB_GAMEPAD_DPAD_UP, "down": B.XUSB_GAMEPAD_DPAD_DOWN,
    "left": B.XUSB_GAMEPAD_DPAD_LEFT, "right": B.XUSB_GAMEPAD_DPAD_RIGHT,
}

players = {}  # player number (1-4) -> websocket


def clamp(v):
    try:
        return max(-1.0, min(1.0, float(v)))
    except (TypeError, ValueError):
        return 0.0


def apply(pad, s):
    pressed = s.get("buttons", [])
    pad.reset()
    for name in pressed:
        if name in BUTTONS:
            pad.press_button(button=BUTTONS[name])
    pad.left_trigger(value=255 if "lt" in pressed else 0)
    pad.right_trigger(value=255 if "rt" in pressed else 0)
    ls, rs = s.get("ls", [0, 0]), s.get("rs", [0, 0])
    pad.left_joystick_float(x_value_float=clamp(ls[0]), y_value_float=clamp(ls[1]))
    pad.right_joystick_float(x_value_float=clamp(rs[0]), y_value_float=clamp(rs[1]))
    pad.update()


async def ws_handler(request):
    # Only accept the page this server served (blocks other websites from driving the pad).
    if request.headers.get("Origin") != f"http://{request.host}":
        return web.Response(status=403)

    free = [n for n in range(1, MAX_PLAYERS + 1) if n not in players]
    ws = web.WebSocketResponse(heartbeat=5)
    await ws.prepare(request)
    if not free:
        await ws.send_json({"full": True})
        await ws.close()
        return ws

    player = free[0]
    players[player] = ws
    pad = vg.VX360Gamepad()
    loop = asyncio.get_running_loop()

    def on_rumble(client, target, large_motor, small_motor, led_number, user_data):
        # Called by the driver on another thread when the game rumbles.
        strength = max(large_motor, small_motor)
        loop.call_soon_threadsafe(lambda: asyncio.ensure_future(send(ws, {"rumble": strength})))

    pad.register_notification(callback_function=on_rumble)
    await ws.send_json({"player": player})
    print(f"Player {player} connected ({request.remote})")
    try:
        async for msg in ws:
            if msg.type == WSMsgType.TEXT:
                try:
                    apply(pad, json.loads(msg.data))
                except (ValueError, TypeError, IndexError, AttributeError):
                    pass  # ignore a bad message instead of crashing
    finally:
        apply(pad, {})  # release everything so nothing stays stuck
        try:
            pad.unregister_notification()
        except Exception:
            pass
        del pad  # unplugs this virtual controller
        players.pop(player, None)
        print(f"Player {player} disconnected")
    return ws


async def send(ws, data):
    if not ws.closed:
        try:
            await ws.send_json(data)
        except ConnectionResetError:
            pass


async def index(request):
    return web.FileResponse(WEB / "index.html")


# ---- Saved button layouts (kept on the PC in layouts.json, shared by all phones) ----

LAYOUTS_FILE = pathlib.Path(__file__).parent / "layouts.json"
CONTROL_IDS = set(BUTTONS) | {"lt", "rt", "ls", "rs"}


def read_layouts():
    try:
        data = json.loads(LAYOUTS_FILE.read_text(encoding="utf-8"))
        return data if isinstance(data, dict) else {}
    except (OSError, ValueError):
        return {}


def write_layouts(layouts):
    tmp = LAYOUTS_FILE.with_suffix(".tmp")
    tmp.write_text(json.dumps(layouts, indent=2), encoding="utf-8")
    tmp.replace(LAYOUTS_FILE)


def clean_layout(raw):
    """Keep only known controls and sane numbers, so a bad request can't break the file."""
    out = {}
    controls = raw.get("controls", {}) if isinstance(raw, dict) else {}
    for cid, c in controls.items():
        if cid not in CONTROL_IDS or not isinstance(c, dict):
            continue
        try:
            out[cid] = {
                "cx": round(min(1.0, max(0.0, float(c.get("cx", 0.5)))), 4),
                "cy": round(min(1.0, max(0.0, float(c.get("cy", 0.5)))), 4),
                "s": round(min(2.5, max(0.5, float(c.get("s", 1)))), 2),
                "hidden": bool(c.get("hidden", False)),
            }
        except (TypeError, ValueError):
            continue
    return {"controls": out}


def same_origin(request):
    return request.headers.get("Origin") in (None, f"http://{request.host}")


async def list_layouts(request):
    return web.json_response({"layouts": read_layouts()})


async def save_layout(request):
    if not same_origin(request):
        return web.Response(status=403)
    name = request.match_info["name"].strip()[:30]
    if not name or name.lower() == "default":
        return web.json_response({"error": "Pick another name"}, status=400)
    try:
        body = await request.json()
    except ValueError:
        return web.json_response({"error": "Bad data"}, status=400)
    layouts = read_layouts()
    layouts[name] = clean_layout(body)
    write_layouts(layouts)
    print(f"Layout saved: {name}")
    return web.json_response({"ok": True, "name": name})


async def delete_layout(request):
    if not same_origin(request):
        return web.Response(status=403)
    layouts = read_layouts()
    if layouts.pop(request.match_info["name"], None) is not None:
        write_layouts(layouts)
    return web.json_response({"ok": True})


def lan_addresses():
    found = set()
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))  # no data is sent; this just picks the Wi-Fi address
        found.add(s.getsockname()[0])
        s.close()
    except OSError:
        pass
    try:
        for ip in socket.gethostbyname_ex(socket.gethostname())[2]:
            if not ip.startswith("127."):
                found.add(ip)
    except OSError:
        pass
    return sorted(found)


async def on_startup(app):
    print("\nPhone Gamepad is running. On each phone, open Chrome and go to:")
    for ip in lan_addresses():
        print(f"   Wi-Fi:  http://{ip}:{PORT}")
    print(f"   USB:    http://localhost:{PORT}  (after adb reverse)")
    print(f"Up to {MAX_PLAYERS} phones. Press Ctrl+C to stop.\n")


app = web.Application()
app.router.add_get("/ws", ws_handler)
app.router.add_get("/layouts", list_layouts)
app.router.add_put("/layouts/{name}", save_layout)
app.router.add_delete("/layouts/{name}", delete_layout)
app.router.add_get("/", index)
app.router.add_static("/", WEB)
app.on_startup.append(on_startup)

if __name__ == "__main__":
    web.run_app(app, host="0.0.0.0", port=PORT, print=None)
