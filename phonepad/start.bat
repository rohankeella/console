@echo off
cd /d %~dp0
adb reverse tcp:8000 tcp:8000
python server.py
pause
