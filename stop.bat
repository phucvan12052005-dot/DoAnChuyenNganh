@echo off
setlocal
if not exist "%~dp0start.bat" (
    echo Khong tim thay start.bat trong thu muc du an.
    pause
    exit /b 1
)
call "%~dp0start.bat" --stop
exit /b %errorlevel%
