@echo off
setlocal enabledelayedexpansion

set "BDIR=%cd%"
if exist "file" rmdir /s /q "file"
mkdir "file"
cd /d "file" || exit /b 1

:: http
call :proxy "http" "https://fastly.jsdelivr.net/gh/jetkai/proxy-list@main/online-proxies/txt/proxies-http.txt"
call :proxy "http" "https://www.proxy-list.download/api/v1/get?type=http"
call :proxy "http" "https://raw.githubusercontent.com/TheSpeedX/PROXY-List/master/http.txt"
call :proxy "http" "https://cdn.jsdelivr.net/gh/monosans/proxy-list@main/proxies/http.txt"
:: https
call :proxy "https" "https://fastly.jsdelivr.net/gh/jetkai/proxy-list@main/online-proxies/txt/proxies-https.txt"
call :proxy "https" "https://fastly.jsdelivr.net/gh/roosterkid/openproxylist@main/HTTPS_RAW.txt"
call :proxy "https" "https://www.proxy-list.download/api/v1/get?type=https"
:: socks4
call :proxy "socks4" "https://fastly.jsdelivr.net/gh/jetkai/proxy-list@main/online-proxies/txt/proxies-socks4.txt"
call :proxy "socks4" "https://fastly.jsdelivr.net/gh/TheSpeedX/PROXY-List@master/socks4.txt"
call :proxy "socks4" "https://fastly.jsdelivr.net/gh/roosterkid/openproxylist@main/SOCKS4_RAW.txt"
call :proxy "socks4" "https://www.proxy-list.download/api/v1/get?type=socks4"
call :proxy "socks4" "https://cdn.jsdelivr.net/gh/monosans/proxy-list@main/proxies/socks4.txt"
:: socks5
call :proxy "socks5" "https://fastly.jsdelivr.net/gh/jetkai/proxy-list@main/online-proxies/txt/proxies-socks5.txt"
call :proxy "socks5" "https://fastly.jsdelivr.net/gh/hookzof/socks5_list@master/proxy.txt"
call :proxy "socks5" "https://fastly.jsdelivr.net/gh/TheSpeedX/PROXY-List@master/socks5.txt"
call :proxy "socks5" "https://fastly.jsdelivr.net/gh/roosterkid/openproxylist@main/SOCKS5_RAW.txt"
call :proxy "socks5" "https://www.proxy-list.download/api/v1/get?type=socks5"
call :proxy "socks5" "https://raw.githubusercontent.com/TheSpeedX/PROXY-List/master/socks5.txt"
call :proxy "socks5" "https://api.proxyscrape.com/v2/?request=getproxies&protocol=socks5&timeout=10000&country=all&simplified=true"
call :proxy "socks5" "https://cdn.jsdelivr.net/gh/monosans/proxy-list@main/proxies/socks5.txt"
call :proxy "socks5" "https://cdn.jsdelivr.net/gh/clarketm/proxy-list@master/proxy-list-raw.txt"
call :proxy "socks5" "https://cdn.jsdelivr.net/gh/manuGMG/proxy-365@main/SOCKS5.txt"
call :proxy "socks5" "https://caliph.my.id/proxy/socks5.txt"
call :proxy "socks5" "https://cdn.jsdelivr.net/gh/hookzof/socks5_list@master/proxy.txt"

for %%f in (*.txt) do (
    call :dedup "%%f"
)

cd /d "%BDIR%" || exit /b 1
echo.
echo Done!
pause
exit /b 0

:proxy
set "proto=%~1"
set "url=%~2"
set "tmp=temp_%proto%.txt"
set "safe=%tmp%.safe"
set "norm=%tmp%.norm"
set "clean=%tmp%.clean"
set "protofile=%clean%.proto"

if exist "%tmp%" del /f /q "%tmp%"
if exist "%safe%" del /f /q "%safe%"
if exist "%norm%" del /f /q "%norm%"
if exist "%clean%" del /f /q "%clean%"
if exist "%protofile%" del /f /q "%protofile%"

curl -fsSL --connect-timeout 10 --max-time 30 -o "%tmp%" "!url!"
if errorlevel 1 (
    echo Warning: failed to fetch !url! >&2
    if exist "%tmp%" del /f /q "%tmp%"
    goto :eof
)

:: Keep only lines made of [0-9.:] and whitespace so cmd never parses HTML/special chars
findstr /v /r /c:"[^0-9.: 	]" "%tmp%" > "%safe%" 2>nul

:: Trim surrounding whitespace, reject multi-token lines, and normalize to CRLF
(
    for /f "usebackq tokens=1,2" %%a in ("%safe%") do (
        if "%%b"=="" echo(%%a
    )
) > "%norm%"

findstr /r /c:"^[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*:[0-9][0-9]*$" "%norm%" > "%clean%" 2>nul

for %%A in ("%clean%") do if %%~zA gtr 0 (
    type "%clean%" >> "%proto%.txt"
    (
        for /f "usebackq delims=" %%i in ("%clean%") do (
            echo(%proto%://%%i
        )
    ) > "%protofile%"
    type "%protofile%" >> "%proto%_with_protocol.txt"
    type "%protofile%" >> "all.txt"
)

if exist "%tmp%" del /f /q "%tmp%"
if exist "%safe%" del /f /q "%safe%"
if exist "%norm%" del /f /q "%norm%"
if exist "%clean%" del /f /q "%clean%"
if exist "%protofile%" del /f /q "%protofile%"
goto :eof

:dedup
if not exist "%~1" goto :eof
set "prev="
(
    for /f "usebackq delims=" %%a in (`sort "%~1"`) do (
        if not "%%a"=="!prev!" (
            echo(%%a
            set "prev=%%a"
        )
    )
) > "%~1.tmp"
move /y "%~1.tmp" "%~1" >nul
goto :eof
