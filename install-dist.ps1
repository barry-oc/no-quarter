# No Quarter - fast installer for colleagues (Windows PowerShell).
# Pulls the prebuilt image from GHCR instead of building (no ~5 GB source build).
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

function Log($msg, $color = "Gray") {
    Write-Host "[No Quarter] $msg" -ForegroundColor $color
}

if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Log "Docker is required but was not found." "Red"
    Log "Install Docker Desktop: https://www.docker.com/products/docker-desktop/" "Red"
    exit 1
}

# GHCR login is required once to pull a private image.
docker login ghcr.io 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Log "Log in to GitHub Container Registry (a PAT with 'read:packages' scope)." "Cyan"
    docker login ghcr.io
}

# Create .env.safe with a random database password if missing.
if (-not (Test-Path ".env.safe")) {
    $chars = (48..57) + (65..90) + (97..122)
    $pass = -join (1..24 | ForEach-Object { [char]($chars | Get-Random) })
    (Get-Content ".env.safe.example" -Raw) -replace 'replace-with-a-long-random-password', $pass | Set-Content -NoNewline ".env.safe"
    Log "Generated .env.safe with a random database password." "Green"
}

Log "Pulling the prebuilt image and starting..." "Cyan"
docker compose --env-file .env.safe -f docker-compose.dist.yml up -d

Write-Host ""
Log "Console:  http://127.0.0.1:8787" "Green"
Log "Username: admin   (set a console password on first boot)" "Green"
