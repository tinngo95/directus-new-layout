#!/usr/bin/env pwsh

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Directus Development Server" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Get project root
$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$apiDir = Join-Path $projectRoot "api"

# Check and start database
Write-Host "[1/3] Checking Docker database..." -ForegroundColor Yellow
$postgresRunning = docker ps --filter "name=directus-postgres-1" --filter "status=running" -q
if (-not $postgresRunning) {
    Write-Host "  Starting PostgreSQL database..." -ForegroundColor Cyan
    docker compose up -d postgres
    Start-Sleep -Seconds 3
}
Write-Host "  OK - Database ready" -ForegroundColor Green

# Setup environment
Write-Host "[2/3] Setting up environment..." -ForegroundColor Yellow
$env:NODE_ENV = 'development'
$env:SERVE_APP = 'true'
Write-Host "  OK - Environment ready" -ForegroundColor Green

# Start server
Write-Host "[3/3] Starting Directus server..." -ForegroundColor Yellow
Write-Host ""
Write-Host "Starting server at http://localhost:8055" -ForegroundColor Cyan
Write-Host "Admin Email: admin@directus.io" -ForegroundColor Cyan
Write-Host "Admin Password: admin" -ForegroundColor Cyan
Write-Host ""

Push-Location $apiDir
& node "$projectRoot\node_modules\.pnpm\tsx@4.20.6\node_modules\tsx\dist\cli.mjs" src/start.ts
Pop-Location


