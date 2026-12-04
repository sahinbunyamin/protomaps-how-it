# Extract Regional UK / England & Wales PMTiles from Daily Protomaps Builds
# Check latest build URL at: https://maps.protomaps.com/builds
param(
    [string]$BuildUrl = "https://build.protomaps.com/20261201.pmtiles"
)

if (-not (Test-Path ".\pmtiles.exe")) {
    Write-Error "pmtiles.exe not found in current directory. Download it from https://github.com/protomaps/go-pmtiles/releases"
    exit 1
}

Write-Host "Extracting England & Wales (Zoom 0-10)..." -ForegroundColor Cyan
.\pmtiles.exe extract $BuildUrl england_wales_z10.pmtiles --bbox=-5.75,49.90,1.80,55.85 --maxzoom=10

Write-Host "Extracting Full UK Overview (Zoom 0-10)..." -ForegroundColor Cyan
.\pmtiles.exe extract $BuildUrl uk_overview_z10.pmtiles --bbox=-8.65,49.85,1.80,60.86 --maxzoom=10

Write-Host "Verifying extracted archives..." -ForegroundColor Green
.\pmtiles.exe show england_wales_z10.pmtiles
.\pmtiles.exe show uk_overview_z10.pmtiles
