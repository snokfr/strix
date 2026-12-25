@echo off
setlocal
set "GOEXE="
where go >nul 2>nul
if not errorlevel 1 set "GOEXE=go"
if not defined GOEXE if exist "C:\Program Files\Go\bin\go.exe" set "GOEXE=C:\Program Files\Go\bin\go.exe"
if not defined GOEXE (
    echo Go was not found.
    echo Install Go 1.27 or newer from https://go.dev/dl/ and run build.cmd again.
    exit /b 1
)
"%GOEXE%" build -o strixc.exe .
if errorlevel 1 (
    echo.
    echo Build failed. Read the error above, fix it, and run build.cmd again.
    exit /b 1
)
echo Built strixc.exe
echo Try it: strixc examples\hello.st -o hello
exit /b 0
