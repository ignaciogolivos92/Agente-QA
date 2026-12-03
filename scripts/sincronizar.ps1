# Baja de GitHub lo último (por ejemplo, conocimiento/ aprendido en el otro equipo).
# Lo ejecuta el hook SessionStart de .claude/settings.json al abrir Claude.
# Lo que imprime llega a Claude como contexto de la sesión.

$repo = Split-Path -Parent $PSScriptRoot
Set-Location $repo

git pull --rebase --autostash --quiet 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Output 'Sincronización: el repositorio está al día con GitHub.'
    exit 0
}

# Si el rebase quedó a medias, se deshace para no dejar el repo trabado.
if (Test-Path (Join-Path $repo '.git/rebase-merge')) { git rebase --abort 2>$null }
if (Test-Path (Join-Path $repo '.git/rebase-apply')) { git rebase --abort 2>$null }
Write-Output 'Sincronización: NO se pudo bajar lo último de GitHub (sin conexión o conflicto). Avísale al usuario antes de trabajar: conocimiento/ puede no tener lo aprendido en el otro equipo.'
exit 0
