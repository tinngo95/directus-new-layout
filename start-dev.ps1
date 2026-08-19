#!/usr/bin/env pwsh

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$nodeDir = Join-Path $projectRoot '.tools\node-v22.23.2-win-x64'
$nodeExe = Join-Path $nodeDir 'node.exe'
$port = 8055
$databaseName = 'directus'

if (-not (Test-Path $nodeExe)) {
	throw "Node 22 portable was not found at $nodeExe"
}

$listeners = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue

foreach ($serverPid in @($listeners | Select-Object -ExpandProperty OwningProcess -Unique)) {
	$process = Get-CimInstance Win32_Process -Filter "ProcessId=$serverPid"

	if ($process.CommandLine -match 'directus-long') {
		Write-Host "Stopping the existing Axis process on port $port (PID $serverPid)..." -ForegroundColor Yellow
		Stop-Process -Id $serverPid -Force
	} else {
		throw "Port $port is already used by an unrelated process (PID $serverPid)."
	}
}

$postgresRunning = docker ps --filter 'name=directus-postgres-1' --filter 'status=running' -q

if (-not $postgresRunning) {
	docker compose up -d postgres
}

$env:Path = "$nodeDir;$env:Path"
$env:NODE_ENV = 'development'
$env:SERVE_APP = 'true'

$postgresReady = $false

for ($attempt = 0; $attempt -lt 30; $attempt++) {
	docker exec directus-postgres-1 pg_isready -U postgres -d postgres *> $null

	if ($LASTEXITCODE -eq 0) {
		$postgresReady = $true
		break
	}

	Start-Sleep -Seconds 1
}

if (-not $postgresReady) {
	throw 'PostgreSQL did not become ready in time.'
}

$databaseExists = docker exec directus-postgres-1 psql -U postgres -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='$databaseName'"

if ($databaseExists.Trim() -ne '1') {
	Write-Host "Creating database $databaseName..." -ForegroundColor Yellow
	docker exec directus-postgres-1 createdb -U postgres $databaseName
}

$systemTablesExist = docker exec directus-postgres-1 psql -U postgres -d $databaseName -tAc "SELECT to_regclass('public.directus_users') IS NOT NULL"

Write-Host 'Directus 11.17.4 Axis branch' -ForegroundColor Cyan
Write-Host 'URL: http://localhost:8055/admin' -ForegroundColor Cyan
Write-Host 'Email: admin@directus.io' -ForegroundColor Cyan
Write-Host 'Password: admin' -ForegroundColor Cyan

Push-Location (Join-Path $projectRoot 'api')

try {
	if ($systemTablesExist.Trim() -ne 't') {
		Write-Host 'Bootstrapping Directus database...' -ForegroundColor Yellow
		& (Join-Path $nodeDir 'pnpm.cmd') exec tsx src/cli/run.ts bootstrap

		if ($LASTEXITCODE -ne 0) {
			throw 'Directus database bootstrap failed.'
		}
	}

	& (Join-Path $nodeDir 'pnpm.cmd') exec tsx src/start.ts
} finally {
	Pop-Location
}
