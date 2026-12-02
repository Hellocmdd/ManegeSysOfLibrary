@echo off
rem One-key launcher for the library project (Windows).
rem Keep this file ASCII-only for cmd.exe compatibility.
rem
rem Usage: start.bat [--content=all|backend|frontend|database]
rem
rem cmd.exe splits batch parameters on "=", "," and ";" just like a "for"
rem delimiter list, so "--content=all" really arrives as two parameters:
rem "--content" and "all". All of these spellings are accepted:
rem   start.bat --content=all   start.bat --content all   start.bat all
setlocal
cd /d "%~dp0"

set "CONTENT=frontend"

:parse
if "%~1"=="" goto parsed
set "ARG=%~1"
if /I "%ARG%"=="--help" goto usage
if /I "%ARG%"=="-h" goto usage
if /I "%ARG%"=="--content" goto content_next

rem Fallback for shells or callers that pass "--content=value" as one token.
set "VAL="
if /I "%ARG:~0,10%"=="--content=" set "VAL=%ARG:~10%"
if defined VAL goto content_assign

if /I "%ARG%"=="all" goto arg_all
if /I "%ARG%"=="backend" goto arg_backend
if /I "%ARG%"=="frontend" goto arg_frontend
if /I "%ARG%"=="database" goto arg_database
echo Unknown argument: %ARG%
goto usage_error

:content_next
shift
if "%~1"=="" goto missing_value
set "VAL=%~1"

:content_assign
set "CONTENT=%VAL%"
shift
goto parse

:missing_value
echo Missing value for --content
goto usage_error

:arg_all
set "CONTENT=all"
shift
goto parse

:arg_backend
set "CONTENT=backend"
shift
goto parse

:arg_frontend
set "CONTENT=frontend"
shift
goto parse

:arg_database
set "CONTENT=database"
shift
goto parse

:parsed
if /I "%CONTENT%"=="all" goto content_all
if /I "%CONTENT%"=="backend" goto content_backend
if /I "%CONTENT%"=="frontend" goto content_frontend
if /I "%CONTENT%"=="database" goto content_database
echo Invalid --content value: %CONTENT%
goto usage_error

:ensure_env
if not exist ".env" if exist ".env.example" (
    copy /y ".env.example" ".env" >nul
    if errorlevel 1 (
        echo Failed to create .env from .env.example.
        exit /b 1
    )
    echo [hint] created repo root .env from .env.example; fill DB_PASSWORD before connecting
)
goto :eof

:start_db
where docker >nul 2>&1
if errorlevel 1 (
    echo Docker not found. Install Docker first, or use --content=frontend.
    exit /b 1
)
echo == Starting Docker MySQL ==
docker compose up -d --wait
if errorlevel 1 exit /b 1
goto :eof

:content_all
call :ensure_env
if errorlevel 1 exit /b 1
call :start_db
if errorlevel 1 exit /b 1
echo == Checking JDBC connection ==
call "%~dp0src\backend\start.bat"
echo Browser: http://127.0.0.1:5000
echo Java CLI is available via: start.bat --content=backend
call "%~dp0src\frontend\start.bat"
exit /b 0

:content_backend
call :ensure_env
if errorlevel 1 exit /b 1
call :start_db
if errorlevel 1 exit /b 1
call "%~dp0src\backend\start.bat" --cli
exit /b 0

:content_frontend
call :ensure_env
if errorlevel 1 exit /b 1
echo Browser: http://127.0.0.1:5000
call "%~dp0src\frontend\start.bat"
exit /b 0

:content_database
call :ensure_env
if errorlevel 1 exit /b 1
call :start_db
if errorlevel 1 exit /b 1
echo Database is up. Run start.bat --content=frontend to start the web app.
exit /b 0

:usage
echo Usage: start.bat [--content=all^|backend^|frontend^|database]
echo   --content=all       start database, check JDBC, then run frontend in foreground
echo   --content=backend   start database, then run Java CLI in foreground
echo   --content=frontend  run frontend only ^(default^)
echo   --content=database  start Docker MySQL only
echo Alt forms: start.bat --content all, start.bat all
exit /b 0

:usage_error
call :usage
exit /b 1