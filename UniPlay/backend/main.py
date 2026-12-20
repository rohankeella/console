from pathlib import Path

from fastapi import FastAPI, WebSocket
from fastapi.responses import FileResponse, RedirectResponse
from fastapi.staticfiles import StaticFiles

from controller_bridge import handle_controller_websocket
from profiles.router import router as profiles_router
from users.router import router as users_router

app = FastAPI(title="UniPlay Backend", version="0.1.0")
_STATIC_DIR = Path(__file__).resolve().parent / "static"

app.mount("/static", StaticFiles(directory=_STATIC_DIR), name="static")
app.include_router(users_router, prefix="/api/v1/users", tags=["users"])
app.include_router(profiles_router, prefix="/api/v1/profiles", tags=["profiles"])


@app.get("/", include_in_schema=False)
def root_redirect() -> RedirectResponse:
    return RedirectResponse(url="/controller")


@app.get("/controller", include_in_schema=False)
def controller_ui() -> FileResponse:
    return FileResponse(_STATIC_DIR / "controller.html")


@app.get("/manifest.webmanifest", include_in_schema=False)
def pwa_manifest() -> FileResponse:
    return FileResponse(
        _STATIC_DIR / "manifest.webmanifest",
        media_type="application/manifest+json",
    )


@app.get("/sw.js", include_in_schema=False)
def service_worker() -> FileResponse:
    return FileResponse(
        _STATIC_DIR / "sw.js",
        media_type="application/javascript",
        headers={"Service-Worker-Allowed": "/"},
    )


@app.get("/offline.html", include_in_schema=False)
def offline_page() -> FileResponse:
    return FileResponse(_STATIC_DIR / "offline.html")


@app.websocket("/ws/controller")
async def controller_ws(websocket: WebSocket) -> None:
    await handle_controller_websocket(websocket)


@app.get("/health")
def health_check() -> dict[str, str]:
    """Liveness check for CI and container probes."""
    return {"status": "ok"}
