# Verify that offline JS/CSS libraries are valid assets (not HTML error pages)
$files = @("..\viewer\maplibre-gl.js", "..\viewer\maplibre-gl.css", "..\viewer\pmtiles.js")

foreach ($f in $files) {
    if (-not (Test-Path $f)) {
        Write-Warning "Missing file: $f"
        continue
    }
    $firstLine = Get-Content $f -TotalCount 1
    $size = (Get-Item $f).Length
    if ($firstLine -match "<!DOCTYPE html" -or $firstLine -match "<html") {
        Write-Error "$f appears to be an HTML page instead of a JS/CSS asset!"
    } else {
        Write-Host ("OK: {0} ({1:N0} bytes)" -f $f, $size) -ForegroundColor Green
    }
}
