@echo off
setlocal enabledelayedexpansion

REM Check if Docker is installed
docker --version >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: Docker is not installed or not in PATH
    echo Please install Docker and try again
    exit /b 1
)

REM Check if Docker is running
docker info >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: Docker is not running
    echo Please start Docker and try again
    exit /b 1
)

echo == Docker is installed and running ==

cd Docker

REM Check if the container already exists and is running
docker ps --format "table {{.Names}}" | findstr /c:"sartto-exporter" >nul 2>&1
if %errorlevel% equ 0 (
    echo == Container 'sartto-exporter' is already running ==
    echo == Exiting script - container is already active ==
    cd ..
    exit /b 0
)

REM Check if the container exists but is stopped
docker ps -a --format "table {{.Names}}" | findstr /c:"sartto-exporter" >nul 2>&1
if %errorlevel% equ 0 (
    echo == Container 'sartto-exporter' exists but is stopped, starting it ==
    docker compose up --abort-on-container-exit
) else (
    echo == Building Docker image ==
    docker compose build
    echo == Creating and starting Docker containers ==
    docker compose up --abort-on-container-exit
)

cd ..

echo == Exporting PDFs from Docker container into local ./output directory ==
if not exist output mkdir output
docker cp sartto-exporter:/export/. ./output/