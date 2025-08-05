@echo off
REM Windows batch script for building and testing MakeNif

echo === MakeNif Build Script ===
echo.

if "%1"=="help" goto :help
if "%1"=="clean" goto :clean
if "%1"=="debug" goto :debug
if "%1"=="release" goto :release
if "%1"=="test" goto :test
if "%1"=="demo" goto :demo

:default
echo Building in release mode...
set BUILD_MODE=release
call mix deps.get
call mix compile
goto :test

:release
echo Building in release mode...
set BUILD_MODE=release
call mix deps.get
call mix compile
goto :end

:debug
echo Building in debug mode...
set BUILD_MODE=debug
call mix deps.get
call mix compile
goto :end

:test
echo Running tests...
call mix test
goto :end

:demo
echo Running demo...
if not "%BUILD_MODE%"=="" (
    echo Using BUILD_MODE=%BUILD_MODE%
) else (
    set BUILD_MODE=release
    echo Using default BUILD_MODE=release
)
call elixir demo.exs
goto :end

:clean
echo Cleaning all build artifacts...
call make clean-all
call mix clean
goto :end

:help
echo Usage: build.bat [command]
echo.
echo Commands:
echo   release    - Build in release mode
echo   debug      - Build in debug mode  
echo   test       - Run tests
echo   demo       - Run demo script
echo   clean      - Clean all build artifacts
echo   help       - Show this help
echo.
echo Default: Build in release mode and run tests
goto :end

:end
echo.
echo Build script completed.
