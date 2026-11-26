# Respalda la carpeta conocimiento/ en GitHub (commit + push).
# Solo incluye conocimiento/: no toca otros archivos ni cambios pendientes.
# Lo ejecuta la tarea programada "Agente-QA - Respaldo conocimiento" cada 4 días.

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$log = Join-Path $repo 'respaldo.log'
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

function Write-Log($msg) {
    "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $msg" | Out-File -FilePath $log -Append -Encoding utf8
}

try {
    Set-Location $repo
    git add -- conocimiento
    $cambios = git status --porcelain -- conocimiento
    if (-not $cambios) {
        Write-Log 'Sin cambios en conocimiento/. Nada que respaldar.'
        exit 0
    }
    git commit -q -m "Respaldo de conocimiento $(Get-Date -Format 'yyyy-MM-dd')" -- conocimiento
    git push -q
    if ($LASTEXITCODE -ne 0) { throw "git push terminó con código $LASTEXITCODE" }
    Write-Log "Respaldo subido: $(@($cambios).Count) archivo(s)."
}
catch {
    Write-Log "ERROR: $_"
    exit 1
}
