# No Quarter - one-command installer/launcher (Windows PowerShell)
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

function Log($msg, $color = "Gray") {
    Write-Host "[No Quarter] $msg" -ForegroundColor $color
}

# 1. Check Docker
if (-not (Get-Command docker -ErrorAction SilentlyContinue)) {
    Log "Docker is required but was not found." "Red"
    Log "Install Docker Desktop: https://www.docker.com/products/docker-desktop/" "Red"
    exit 1
}
Log "Docker found: $((docker --version))"

# 2. Create .env.safe with a random database password if missing
if (-not (Test-Path ".env.safe")) {
    $chars = (48..57) + (65..90) + (97..122)   # 0-9 A-Z a-z
    $pass = -join (1..24 | ForEach-Object { [char]($chars | Get-Random) })
    (Get-Content ".env.safe.example" -Raw) -replace 'replace-with-a-long-random-password', $pass | Set-Content -NoNewline ".env.safe"
    Log "Generated .env.safe with a random database password." "Green"
} else {
    Log ".env.safe already exists - keeping it."
}

# 3. Build + start
Log "Building and starting (first run downloads ~5 GB and takes several minutes)..." "Cyan"
docker compose --env-file .env.safe -f docker-compose.safe.yml up -d --build

# 4. Report
Write-Host ""
Log "Console:  http://127.0.0.1:8787" "Green"
Log "Username: admin   (set a console password on first boot)" "Green"
Write-Host ""
Log "Useful:   docker compose --env-file .env.safe -f docker-compose.safe.yml logs -f artex" "DarkGray"
Log "Stop:     docker compose --env-file .env.safe -f docker-compose.safe.yml down" "DarkGray"
