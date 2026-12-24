# Phone Gamepad

Turn up to 4 phones into Xbox controllers for a Windows PC and play local multiplayer games with friends. No app to install on the phones: each phone opens a web page in Chrome.

- Up to 4 players, each phone is its own controller (Player 1–4)
- Works over Wi-Fi, or over a USB cable for one phone
- Rumble: the phone vibrates when the game rumbles (Android)
- Custom layouts: move, resize and hide buttons, then save the layout by name

## What you need

- A **Windows 10 or 11 PC** to run the server (the virtual controllers only work on Windows)
- **Python 3** on that PC
- Phones with **Chrome**, on the **same Wi-Fi** as the PC
- A game that supports Xbox controllers

## One-time setup (on the Windows PC)

1. Install Python 3 from [python.org](https://www.python.org/downloads/). In the installer, tick **Add Python to PATH**.
2. Open the `phone-gamepad` folder, type `cmd` in the File Explorer address bar and press Enter. Then run:
   ```
   pip install -r requirements.txt
   ```
   If it offers to install the **ViGEmBus** driver, say yes. The controllers need it.
3. The first time you start the server, Windows Firewall asks about Python. Tick **Private networks** and click **Allow**. Without this, phones on Wi-Fi can't connect.

## Every time you play

1. Double-click **`start.bat`** in the `phone-gamepad` folder. It prints an address like:
   ```
   Wi-Fi:  http://192.168.1.20:8000
   ```
2. On each phone, open **Chrome** and type that address.
3. Each phone shows **Player 1**, **Player 2**, and so on. Tap the screen once to go full screen.
4. Start your game.

A 5th phone sees "4 players already connected".

## Customize the buttons

1. Tap **✎ Edit layout** at the top of the controller.
2. **Drag** any button or stick to move it. Tap one to select it, then use **− Size** / **+ Size**, or **Hide** to remove it (hidden controls show faded while editing so you can bring them back).
3. Tap **Save** and give the layout a name (for example `Racing` or `Rohan`). **Save as…** makes a copy under a new name.
4. Tap **Done** to play.

Layouts are saved on the PC in `phone-gamepad/layouts.json`, so every phone can pick any saved layout from the drop-down in edit mode, and they survive restarts. Each phone remembers the layout it used last. **Reset** puts every control back to the default design, and **Delete** removes the selected layout. The **⇅** button moves the edit panel to the bottom of the screen if it covers something.

## Tips

- Set each phone's screen timeout to 5–10 minutes. Over Wi-Fi, Chrome isn't allowed to keep the screen awake by itself.
- 5 GHz Wi-Fi feels faster than 2.4 GHz.
- **USB for one phone:** turn on USB debugging on the phone, plug it in, and open `http://localhost:8000` on it. `start.bat` sets this up automatically if `adb` is installed.
- If a game ignores the controllers, check that it supports Xbox controllers. Some online games with anti-cheat block virtual controllers.

## Troubleshooting

| Problem | Fix |
| --- | --- |
| Phone says "Not connected" | Check the phone is on the same Wi-Fi as the PC, the server window is open, and Python is allowed in Windows Firewall (Private networks). |
| `pip install` fails on vgamepad | Install the ViGEmBus driver from its [releases page](https://github.com/nefarius/ViGEmBus/releases), then run `pip install -r requirements.txt` again. |
| Buttons work but the game doesn't react | Open **Set up USB game controllers** (`joy.cpl`) in Windows: you should see one "Controller (XBOX 360 For Windows)" per phone. If they're there, the game may not support controllers or may need them enabled in its settings. |
| Layout didn't save | The PC server must be running; layouts are stored on the PC. |

## Project structure

```
phone-gamepad/
  server.py         PC server: creates the virtual Xbox controllers, serves the page, stores layouts
  start.bat         Starts the server (and sets up USB if adb is installed)
  requirements.txt  Python packages: aiohttp, vgamepad
  web/
    index.html      The controller page that runs on each phone (including the layout editor)
    manifest.json   Lets Chrome add the page to the home screen
    sw.js           Offline cache for the page
```
