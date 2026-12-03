# Respalda la carpeta conocimiento/ en GitHub (commit + pull --rebase + push).
# Solo incluye conocimiento/: no toca otros archivos ni cambios pendientes.
# Antes de subir combina lo que haya subido el otro equipo (.gitattributes usa merge=union
# en conocimiento/, así que las líneas de ambos equipos se conservan).
# Lo ejecuta la tarea programada "Agente-QA - Respaldo conocimiento" una vez al día.

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$log = Join-Path $repo 'respaldo.log'
$equipo = $env:COMPUTERNAME
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')

function Write-Log($msg) {
    "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  [$equipo]  $msg" | Out-File -FilePath $log -Append -Encoding utf8
}

function Invoke-Git {
    # Ejecuta git y lanza un error si termina mal (git no lo hace solo).
    git @args
    if ($LASTEXITCODE -ne 0) { throw "git $($args -join ' ') terminó con código $LASTEXITCODE" }
}

try {
    Set-Location $repo

    git add -- conocimiento
    $cambios = git status --porcelain -- conocimiento
    if ($cambios) {
        Invoke-Git commit -q -m "Respaldo de conocimiento $(Get-Date -Format 'yyyy-MM-dd') ($equipo)" -- conocimiento
    }

    # Combina lo del otro equipo y sube. Reintenta si el otro subió algo justo en medio.
    $subido = $false
    for ($intento = 1; $intento -le 3 -and -not $subido; $intento++) {
        git pull -q --rebase --autostash
        if ($LASTEXITCODE -ne 0) {
            if ((Test-Path '.git/rebase-merge') -or (Test-Path '.git/rebase-apply')) { git rebase --abort }
            throw "No se pudo combinar con GitHub (conflicto fuera de conocimiento/ o sin conexión). Resolver a mano con git pull."
        }
        if (-not (git log --oneline '@{u}..HEAD')) { $subido = $true; break }
        git push -q
        if ($LASTEXITCODE -eq 0) { $subido = $true }
    }
    if (-not $subido) { throw 'git push falló 3 veces.' }

    if ($cambios) { Write-Log "Respaldo subido: $(@($cambios).Count) archivo(s)." }
    else { Write-Log 'Sin cambios locales en conocimiento/. Repositorio al día con GitHub.' }
}
catch {
    Write-Log "ERROR: $_"
    exit 1
}
