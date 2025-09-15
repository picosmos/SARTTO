#!/bin/bash

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    echo "Error: Docker is not installed or not in PATH"
    echo "Please install Docker and try again"
    exit 1
fi

# Check if Docker is running
if ! docker info &> /dev/null; then
    echo "Error: Docker is not running"
    echo "Please start Docker and try again"
    exit 1
fi

echo "== Docker is installed and running =="

cd Docker

# Check if the container already exists and is running
if docker ps --format "table {{.Names}}" | grep -q "sartto-exporter"; then
    echo "== Container 'sartto-exporter' is already running =="
    echo "== Exiting script - container is already active =="
    exit 0
fi

# Check if the container exists but is stopped
if docker ps -a --format "table {{.Names}}" | grep -q "sartto-exporter"; then
    echo "== Container 'sartto-exporter' exists but is stopped, starting it =="
    docker compose up
else
    echo "== Building Docker image =="
    docker compose build
    echo "== Creating and starting Docker containers =="
    docker compose up
fi
cd ..

echo "== Exporting PDFs from Docker container into local ./output directory =="
mkdir -p output
docker cp sartto-exporter:/export/. ./output/