# Ordena las evidencias sueltas en evidencias/<app>/<fecha>/ según el prefijo del nombre
# (agri-..., usm-..., serveq-..., EXQ-... = ticket de ServeQ) y la fecha del archivo.
# Lo que no tiene prefijo de app va a evidencias/_sin-app/<fecha>/.
# Actualiza las rutas "evidencias/<archivo>" en los .md de conocimiento/, evidencias/ y entregables/,
# y anota cada movimiento en evidencias/INDICE-movidos.csv (para los .docx ya entregados, que no se tocan).
# Se puede correr las veces que haga falta: solo mueve lo que está suelto en evidencias/.
# Uso: powershell -ExecutionPolicy Bypass -File scripts\ordenar-evidencias.ps1 [-Simular]

param([switch]$Simular)

$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$dir = Join-Path $repo 'evidencias'
$indice = Join-Path $dir 'INDICE-movidos.csv'
$prefijos = @{ 'agri' = 'agri'; 'usm' = 'usm'; 'serveq' = 'serveq'; 'EXQ' = 'serveq' }

$movidos = @()
Get-ChildItem $dir -File | Where-Object { $_.Name -notin '.gitkeep', 'INDICE-movidos.csv' } | ForEach-Object {
    $app = '_sin-app'
    if ($_.Name -match '^([A-Za-z]+)[-_]' -and $prefijos.ContainsKey($matches[1])) { $app = $prefijos[$matches[1]] }
    # La fecha del nombre manda (p. ej. log-ejecucion_2026-11-30.md); si no tiene, la del archivo.
    $fecha = if ($_.Name -match '(20\d\d-\d\d-\d\d)') { $matches[1] } else { $_.LastWriteTime.ToString('yyyy-MM-dd') }
    $destDir = Join-Path $dir "$app\$fecha"
    $movidos += [pscustomobject]@{
        Antes   = "evidencias/$($_.Name)"
        Despues = "evidencias/$app/$fecha/$($_.Name)"
        Origen  = $_.FullName
        DestDir = $destDir
    }
}
# Carpetas sueltas de datos de prueba: evidencias/usm-datos -> evidencias/usm/datos
Get-ChildItem $dir -Directory | Where-Object { $_.Name -match '^(agri|usm|serveq)-datos$' } | ForEach-Object {
    $app = $_.Name -replace '-datos$', ''
    $movidos += [pscustomobject]@{
        Antes   = "evidencias/$($_.Name)"
        Despues = "evidencias/$app/datos"
        Origen  = $_.FullName
        DestDir = $null
    }
}

if (-not $movidos) { Write-Output 'No hay evidencias sueltas.'; exit 0 }
if ($Simular) { $movidos | Select-Object Antes, Despues | Format-Table -AutoSize | Out-String -Width 300; exit 0 }

foreach ($m in $movidos) {
    if ($m.DestDir) {
        New-Item -ItemType Directory -Force $m.DestDir | Out-Null
        $dest = Join-Path $m.DestDir (Split-Path $m.Origen -Leaf)
        if (Test-Path $dest) { throw "Ya existe $dest; no se sobrescribe." }
        Move-Item -LiteralPath $m.Origen -Destination $dest
    }
    else {
        $dest = Join-Path $repo ($m.Despues -replace '/', '\')
        if (Test-Path $dest) { throw "Ya existe $dest; no se sobrescribe." }
        New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
        Move-Item -LiteralPath $m.Origen -Destination $dest
    }
}

# Índice para encontrar lo que citan los .docx ya entregados.
$nuevoIndice = -not (Test-Path $indice)
$lineas = $movidos | ForEach-Object { "$($_.Antes),$($_.Despues),$(Get-Date -Format 'yyyy-MM-dd')" }
if ($nuevoIndice) { $lineas = @('antes,despues,movido_el') + $lineas }
$lineas | Out-File -FilePath $indice -Append -Encoding utf8

# Actualiza rutas en los .md (respeta el BOM de cada archivo). Las rutas más largas primero.
$reemplazos = $movidos | Sort-Object { $_.Antes.Length } -Descending
$cambiados = 0
foreach ($base in 'conocimiento', 'evidencias', 'entregables') {
    Get-ChildItem (Join-Path $repo $base) -Recurse -File -Filter *.md | ForEach-Object {
        $bytes = [IO.File]::ReadAllBytes($_.FullName)
        $bom = $bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF
        $texto = [Text.Encoding]::UTF8.GetString($bytes)
        if ($bom) { $texto = $texto.Substring(1) }
        $original = $texto
        foreach ($r in $reemplazos) {
            # Solo la ruta exacta (que no siga un carácter de nombre de archivo).
            $texto = [regex]::Replace($texto, [regex]::Escape($r.Antes) + '(?![\w.-])', $r.Despues)
        }
        if ($texto -ne $original) {
            [IO.File]::WriteAllText($_.FullName, $texto, (New-Object Text.UTF8Encoding($bom)))
            $cambiados++
        }
    }
}
Write-Output "Movidos: $($movidos.Count). Archivos .md con rutas actualizadas: $cambiados. Índice: evidencias/INDICE-movidos.csv"
