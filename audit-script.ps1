Write-Host "================================="
Write-Host "AUDITORIA ESTATICA IEEE 1028"
Write-Host "================================="

$errores = 0

Write-Host "Ejecutando Build..."

dotnet build

if ($LASTEXITCODE -ne 0)
{
    Write-Host "ERROR: Build Fallido"
    $errores++
}

Write-Host "Buscando manejo de excepciones..."

$trycatch = Get-ChildItem -Recurse -Filter *.cs |
Select-String "try"

if ($trycatch.Count -eq 0)
{
    Write-Host "ERROR: No se encontraron bloques try-catch"
    $errores++
}

Write-Host "Buscando comentarios XML..."

$docs = Get-ChildItem -Recurse -Filter *.cs |
Select-String "///"

if ($docs.Count -eq 0)
{
    Write-Host "ERROR: No existe documentación XML"
    $errores++
}

Write-Host "Buscando Console.ReadLine sin validación..."

$input = Get-ChildItem -Recurse -Filter *.cs |
Select-String "int.Parse"

if ($input.Count -gt 0)
{
    Write-Host "RIESGO: Uso de int.Parse detectado"
    $errores++
}

if ($errores -gt 0)
{
    Write-Host "AUDITORIA FALLIDA"
    exit 1
}
else
{
    Write-Host "AUDITORIA APROBADA"
    exit 0
}