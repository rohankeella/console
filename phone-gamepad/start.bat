@echo off
cd /d %~dp0
where adb >nul 2>nul && adb reverse tcp:8000 tcp:8000 >nul 2>nul
python server.py
pause
