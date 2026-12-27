# Roda os testes de tests\. Requer AutoHotkey v2 instalado.
# Uso: .\test.ps1
$ErrorActionPreference = "Stop"

$ahk = "$env:ProgramFiles\AutoHotkey\v2\AutoHotkey64.exe"
if (-not (Test-Path $ahk)) { throw "AutoHotkey v2 nao encontrado em $ahk" }

$encoding = [Console]::OutputEncoding
[Console]::OutputEncoding = [Text.Encoding]::UTF8
try {
    # O AutoHotkey nao tem console: so escreve na tela, e so e esperado, com a saida num pipe
    & $ahk "/ErrorStdOut=UTF-8" (Join-Path $PSScriptRoot "tests\RunTests.ahk") | Out-Host
} finally {
    [Console]::OutputEncoding = $encoding
}
exit $LASTEXITCODE
