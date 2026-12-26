$ErrorActionPreference = 'Stop'

$root = Resolve-Path "$PSScriptRoot/.."
Push-Location $root
try {
    & "$PSScriptRoot/checkver.ps1" '*' -u

    $updated = @(git diff --name-only -- bucket)
    if ($updated.Count -eq 0) {
        Write-Host 'No manifests updated.'
        return
    }

    foreach ($file in ($updated | Sort-Object)) {
        $name = [System.IO.Path]::GetFileNameWithoutExtension($file)
        $version = (Get-Content -LiteralPath $file -Raw | ConvertFrom-Json).version
        $message = if ($version) { "$name`: Update to version $version" } else { "$name`: Update manifest" }

        git add -- $file
        if ($LASTEXITCODE -ne 0) {
            throw "Failed to stage $file"
        }

        git commit -m $message -- $file
        if ($LASTEXITCODE -ne 0) {
            throw "Failed to commit $file"
        }
    }

    git push
    if ($LASTEXITCODE -ne 0) {
        throw 'Failed to push to remote'
    }
} finally {
    Pop-Location
}
