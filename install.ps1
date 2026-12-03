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

# 2. Detect Compose (v2 plugin preferred, standalone as fallback)
$compose = $null
docker compose version *> $null
if ($LASTEXITCODE -eq 0) { $compose = "docker compose" }
elseif (Get-Command docker-compose -ErrorAction SilentlyContinue) { $compose = "docker-compose" }
if (-not $compose) {
    Log "Docker Compose (docker compose or docker-compose) is required but not found." "Red"
    exit 1
}
Log "Compose: $compose"

# 3. Create .env.safe with a random database password if missing
if (-not (Test-Path ".env.safe")) {
    $chars = (48..57) + (65..90) + (97..122)   # 0-9 A-Z a-z
    $pass = -join (1..24 | ForEach-Object { [char]($chars | Get-Random) })
    (Get-Content ".env.safe.example" -Raw) -replace 'replace-with-a-long-random-password', $pass | Set-Content -NoNewline ".env.safe"
    Log "Generated .env.safe with a random database password." "Green"
} else {
    Log ".env.safe already exists - keeping it."
}

# 4. Build + start
Log "Building and starting (first run downloads ~5 GB and takes several minutes)..." "Cyan"
if ($compose -eq "docker compose") {
    docker compose --env-file .env.safe -f docker-compose.safe.yml up -d --build
} else {
    docker-compose --env-file .env.safe -f docker-compose.safe.yml up -d --build
}

# 5. Report
Write-Host ""
Log "Console:  http://127.0.0.1:8787" "Green"
Log "Username: admin   (set a console password on first boot)" "Green"
Write-Host ""
Log "Useful:   $compose --env-file .env.safe -f docker-compose.safe.yml logs -f artex" "DarkGray"
Log "Stop:     $compose --env-file .env.safe -f docker-compose.safe.yml down" "DarkGray"
