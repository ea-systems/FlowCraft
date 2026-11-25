[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$scriptPath = Join-Path $PSScriptRoot 'install.ps1'
$temp = Join-Path ([IO.Path]::GetTempPath()) ('framework-projeto-install-' + [guid]::NewGuid().ToString('N'))

function Assert-True($Condition, $Message) {
    if (-not $Condition) { throw "FAIL: $Message" }
}

try {
    New-Item -ItemType Directory -Path $temp | Out-Null
    & $scriptPath -Target Codex -ProjectPath $temp
    Assert-True (Test-Path (Join-Path $temp '.agents\skills\framework-projeto\SKILL.md')) 'instala o adaptador Codex.'
    Assert-True (Test-Path (Join-Path $temp '.agents\skills\framework-projeto\references\product-owner.md')) 'instala a referência do PO.'
    Assert-True (-not (Test-Path (Join-Path $temp '.claude\plugins\framework-projeto'))) 'não instala Claude quando Target=Codex.'

    $skill = Join-Path $temp '.agents\skills\framework-projeto\SKILL.md'
    $before = Get-Content -Raw -LiteralPath $skill
    $rejected = $false
    try { & $scriptPath -Target Codex -ProjectPath $temp } catch { $rejected = $true }
    Assert-True $rejected 'recusa sobrescrever por padrão.'
    Assert-True ((Get-Content -Raw -LiteralPath $skill) -eq $before) 'preserva arquivo existente após recusa.'

    & $scriptPath -Target Both -ProjectPath $temp -Force
    Assert-True (Test-Path (Join-Path $temp '.claude\plugins\framework-projeto\.claude-plugin\plugin.json')) 'instala o adaptador Claude.'
    Assert-True (Test-Path (Join-Path $temp '.claude\plugins\framework-projeto\commands\negociar.md')) 'instala o comando de negócio.'
    Write-Output 'PASS: testes do instalador'
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force }
}
