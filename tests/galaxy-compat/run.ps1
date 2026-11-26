$ErrorActionPreference = 'Stop'
Push-Location $PSScriptRoot
try {
    lime build windows
    if ($LASTEXITCODE -ne 0) { throw "Flixel compatibility build failed ($LASTEXITCODE)." }
    $exe = (Resolve-Path 'bin/windows/bin/FlixelSmoke.exe').Path
    $output = Join-Path $env:TEMP 'flixel-galaxy-compat-output.log'
    $errorLog = Join-Path $env:TEMP 'flixel-galaxy-compat-error.log'
    $process = Start-Process -FilePath $exe -WorkingDirectory (Split-Path $exe) -WindowStyle Hidden -RedirectStandardOutput $output -RedirectStandardError $errorLog -PassThru
    $completed = $false
    try {
        for ($attempt = 0; $attempt -lt 150; $attempt++) {
            Start-Sleep -Milliseconds 100
            if ((Get-Content $output -Raw -ErrorAction SilentlyContinue) -match 'SMOKE COMPLETE') { $completed = $true; break }
            $process.Refresh()
            if ($process.HasExited) { break }
        }
    } finally {
        $process.Refresh()
        if (-not $process.HasExited) { Stop-Process -Id $process.Id -Force }
    }
    Get-Content $output -ErrorAction SilentlyContinue
    Get-Content $errorLog -ErrorAction SilentlyContinue
    if (-not $completed) { throw 'Flixel compatibility checks did not complete.' }
} finally {
    Pop-Location
}
