# Vigila la organización TCIT en GitHub: repos nuevos y cambios desde la última revisión.
# Si hay novedades, Claude (headless) las analiza, actualiza conocimiento/ y deja un informe
# en entregables/; al final avisa con una notificación de Windows y abre el informe.
# Lo ejecuta la tarea programada "Agente-QA - Vigilancia TCIT" (lunes a viernes 08:30).
# Uso manual: powershell -ExecutionPolicy Bypass -File scripts\vigilancia-tcit.ps1

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$log = Join-Path $repo 'vigilancia-tcit.log'
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User') + ';' + (Join-Path $env:USERPROFILE '.local\bin')
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)

$dirTcit = Join-Path $repo 'conocimiento\tcit'
$estadoPath = Join-Path $dirTcit 'estado-repos.json'
$catalogoPath = Join-Path $dirTcit 'conocimiento.md'
$dirDatos = Join-Path $repo 'entregables\vigilancia-tcit'

function Write-Log($msg) {
    "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $msg" | Out-File -FilePath $log -Append -Encoding utf8
}

function Show-Aviso($titulo, $texto) {
    try {
        [Windows.UI.Notifications.ToastNotificationManager, Windows.UI.Notifications, ContentType = WindowsRuntime] | Out-Null
        [Windows.Data.Xml.Dom.XmlDocument, Windows.Data.Xml.Dom.XmlDocument, ContentType = WindowsRuntime] | Out-Null
        $t = [Security.SecurityElement]::Escape($titulo)
        $c = [Security.SecurityElement]::Escape($texto)
        $xml = New-Object Windows.Data.Xml.Dom.XmlDocument
        $xml.LoadXml("<toast duration='long'><visual><binding template='ToastGeneric'><text>$t</text><text>$c</text></binding></visual></toast>")
        $appId = '{1AC14E77-02E7-4E5D-B744-2EB1AE5198B7}\WindowsPowerShell\v1.0\powershell.exe'
        [Windows.UI.Notifications.ToastNotificationManager]::CreateToastNotifier($appId).Show([Windows.UI.Notifications.ToastNotification]::new($xml))
    } catch { Write-Log "No se pudo mostrar la notificación: $_" }
}

try {
    Set-Location $repo

    # Solo corre en el equipo designado: si corriera en los dos, cada uno generaría su informe
    # y estado-repos.json (JSON, no se combina por líneas) chocaría al respaldar.
    $equipoPath = Join-Path $PSScriptRoot 'vigilancia-equipo.txt'
    $designado = if (Test-Path $equipoPath) { (Get-Content $equipoPath -TotalCount 1).Trim() } else { '' }
    if ($designado -ne $env:COMPUTERNAME) {
        Write-Log "Omitida: este equipo ($env:COMPUTERNAME) no es el designado ('$designado' en scripts/vigilancia-equipo.txt)."
        exit 0
    }

    # Parte desde lo último de GitHub para no trabajar sobre un estado viejo.
    git pull -q --rebase --autostash 2>$null
    if ($LASTEXITCODE -ne 0) {
        if ((Test-Path '.git/rebase-merge') -or (Test-Path '.git/rebase-apply')) { git rebase --abort 2>$null }
        Write-Log 'Aviso: no se pudo bajar lo último de GitHub; se sigue con la copia local.'
    }

    New-Item -ItemType Directory -Force $dirTcit, $dirDatos | Out-Null

    # Cuenta gh con acceso a los repos privados de TCIT, sin cambiar la cuenta activa.
    $env:GH_TOKEN = (gh auth token --user IgnacioGOlivos)
    if (-not $env:GH_TOKEN) { throw 'No se obtuvo el token de gh para IgnacioGOlivos' }

    $ahora = (Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')
    $repos = gh repo list TCIT --limit 2000 --json name,description,pushedAt,createdAt,isArchived,primaryLanguage,defaultBranchRef | ConvertFrom-Json
    if ($LASTEXITCODE -ne 0 -or -not $repos) { throw 'gh repo list falló' }

    # Primera vez: línea base (catálogo + estado) sin analizar nada.
    if (-not (Test-Path $estadoPath)) {
        if (-not (Test-Path $catalogoPath)) {
            $lineas = @(
                '# Conocimiento — Organización TCIT en GitHub', '',
                "Última actualización: $(Get-Date -Format 'yyyy-MM-dd')", '',
                'Catálogo de repos de la organización `TCIT` (acceso con la cuenta gh `IgnacioGOlivos`). Lo mantiene `scripts/vigilancia-tcit.ps1`.',
                'La línea base sale de `gh repo list TCIT` (nombre, descripción, lenguaje, último push). Lo demás es `Observado` en el código salvo que diga `Confirmado`.', '',
                '## Repos relacionados con apps que probamos', '',
                '| Repo | App (`conocimiento/`) | Fuente |', '|---|---|---|',
                '| TCIT/farm-manager | agri | memoria del proyecto (2026-11-26) |',
                '| TCIT/agri-mcp-server | agri | memoria del proyecto (2026-11-26) |',
                '| TCIT/agri-automation-test | agri | memoria del proyecto (2026-11-26) |', '',
                '## Catálogo', '',
                '| Repo | Descripción (GitHub) | Lenguaje | Archivado | Creado | Qué es (análisis) |', '|---|---|---|---|---|---|'
            )
            foreach ($r in ($repos | Sort-Object name)) {
                $desc = if ($r.description) { $r.description -replace '\|', '/' } else { '—' }
                $leng = if ($r.primaryLanguage) { $r.primaryLanguage.name } else { '—' }
                $lineas += "| $($r.name) | $desc | $leng | $(if ($r.isArchived) {'sí'} else {'no'}) | $($r.createdAt.Substring(0,10)) | Sin analizar |"
            }
            $lineas += '', '## Bitácora de cambios', '', '| Fecha | Repo | Qué cambió | Impacto QA | Fuente |', '|---|---|---|---|---|', '',
                       '## Lecciones aprendidas', ''
            $lineas | Out-File -FilePath $catalogoPath -Encoding utf8
        }
        $mapa = [ordered]@{}; foreach ($r in $repos) { $mapa[$r.name] = $r.pushedAt }
        @{ ultimaRevision = $ahora; repos = $mapa } | ConvertTo-Json -Depth 4 | Out-File -FilePath $estadoPath -Encoding utf8
        Write-Log "Línea base creada con $(@($repos).Count) repos."
        exit 0
    }

    $estado = Get-Content $estadoPath -Raw -Encoding utf8 | ConvertFrom-Json
    $desde = $estado.ultimaRevision
    $previos = @{}; $estado.repos.PSObject.Properties | ForEach-Object { $previos[$_.Name] = $_.Value }

    $nuevos = @($repos | Where-Object { -not $previos.ContainsKey($_.name) })
    $modificados = @($repos | Where-Object { $previos.ContainsKey($_.name) -and $_.pushedAt -and ([string]$_.pushedAt -gt [string]$previos[$_.name]) })
    $actuales = @{}; foreach ($r in $repos) { $actuales[$r.name] = $true }
    $desaparecidos = @($previos.Keys | Where-Object { -not $actuales.ContainsKey($_) })

    if (-not ($nuevos.Count + $modificados.Count + $desaparecidos.Count)) {
        Write-Log "Sin novedades desde $desde."
        $estado.ultimaRevision = $ahora
        $estado | ConvertTo-Json -Depth 4 | Out-File -FilePath $estadoPath -Encoding utf8
        exit 0
    }

    # Datos crudos para Claude.
    $fecha = Get-Date -Format 'yyyy-MM-dd'
    $datosPath = Join-Path $dirDatos "datos_$(Get-Date -Format 'yyyy-MM-dd_HHmm').md"
    $d = @("# Novedades TCIT desde $desde hasta $ahora", '')
    $d += "## Repos nuevos ($($nuevos.Count))", ''
    foreach ($r in $nuevos) {
        $leng = if ($r.primaryLanguage) { $r.primaryLanguage.name } else { '—' }
        $d += "- **$($r.name)** — $(if ($r.description) {$r.description} else {'sin descripción'}) | lenguaje: $leng | creado: $($r.createdAt) | rama: $($r.defaultBranchRef.name)"
    }
    $d += '', "## Repos con push nuevo ($($modificados.Count))", ''
    $ErrorActionPreference = 'Continue'   # en PS 5.1 el stderr de gh no debe cortar el script
    foreach ($r in $modificados) {
        $rama = $r.defaultBranchRef.name
        $d += "### $($r.name) (rama principal: $rama, último push: $($r.pushedAt))"
        # Sin --jq: PowerShell 5.1 quita las comillas dobles internas de los argumentos a ejecutables nativos.
        # ConvertFrom-Json (PS 5.1) entrega el arreglo como un solo objeto: se asigna antes de enumerar.
        $jc = (gh api "repos/TCIT/$($r.name)/commits?sha=$rama&since=$desde&per_page=100" 2>$null) -join "`n" | ConvertFrom-Json
        $commits = foreach ($c in $jc) { if ($c.sha) { "- $($c.sha.Substring(0,7)) $($c.commit.author.date.Substring(0,10)) $($c.commit.author.name): $(($c.commit.message -split "`n")[0])" } }
        $jp = (gh pr list -R "TCIT/$($r.name)" --state merged --search "merged:>=$($desde.Substring(0,10))" --json number,title,baseRefName 2>$null) -join "`n" | ConvertFrom-Json
        $prs = foreach ($p in $jp) { if ($p.number) { "- PR #$($p.number) -> $($p.baseRefName): $($p.title)" } }
        if ($commits) { $d += 'Commits en la rama principal:'; $d += $commits } else { $d += 'Sin commits nuevos en la rama principal (el push fue a otras ramas).' }
        if ($prs) { $d += 'PRs mergeados:'; $d += $prs }
        $d += ''
    }
    $ErrorActionPreference = 'Stop'
    if ($desaparecidos.Count) { $d += "## Repos que ya no aparecen (borrados, renombrados o sin acceso)", ''; $desaparecidos | ForEach-Object { $d += "- $_" } }
    $d | Out-File -FilePath $datosPath -Encoding utf8

    $datosRel = $datosPath.Substring($repo.Length + 1) -replace '\\', '/'
    $prompt = "Sigue las instrucciones de scripts/vigilancia-tcit-prompt.md. Fecha de hoy: $fecha. Archivo de datos: $datosRel"
    $ErrorActionPreference = 'Continue'
    $salida = claude -p $prompt --permission-mode acceptEdits `
        --allowedTools 'Read' 'Write' 'Edit' 'Glob' 'Grep' 'Bash(gh api:*)' 'Bash(gh repo view:*)' 'Bash(gh pr view:*)' 'Bash(gh pr list:*)'
    $codigo = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    if ($codigo -ne 0) { throw "claude terminó con código $LASTEXITCODE`: $salida" }

    # Solo se avanza el estado si el análisis terminó bien (si falla, mañana se reintenta todo).
    $mapa = [ordered]@{}; foreach ($r in $repos) { $mapa[$r.name] = $r.pushedAt }
    @{ ultimaRevision = $ahora; repos = $mapa } | ConvertTo-Json -Depth 4 | Out-File -FilePath $estadoPath -Encoding utf8

    $resumen = ($salida | Out-String).Trim()
    Write-Log "Novedades: $($nuevos.Count) nuevos, $($modificados.Count) con cambios, $($desaparecidos.Count) desaparecidos. $resumen"
    Show-Aviso "Novedades TCIT ($($nuevos.Count) nuevos, $($modificados.Count) con cambios)" $resumen
    $informe = Get-ChildItem (Join-Path $repo 'entregables') -Filter "novedades-tcit_$fecha*.md" | Sort-Object LastWriteTime | Select-Object -Last 1
    if ($informe) { Start-Process notepad.exe -ArgumentList "`"$($informe.FullName)`"" }
}
catch {
    Write-Log "ERROR: $_"
    Show-Aviso 'Vigilancia TCIT: error' "$_"
    exit 1
}
