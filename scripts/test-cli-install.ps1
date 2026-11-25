[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$testHome = Join-Path ([IO.Path]::GetTempPath()) ('flowcraft-cli-home-' + [guid]::NewGuid().ToString('N'))
$previousUserProfile = $env:USERPROFILE

function Assert-True($Condition, $Message) {
    if (-not $Condition) { throw "FAIL: $Message" }
}

try {
    New-Item -ItemType Directory -Path $testHome | Out-Null
    $env:USERPROFILE = $testHome
    & node (Join-Path $root 'bin/flowcraft.js') install --target claude

    $commands = Join-Path $testHome '.claude\commands\flowcraft'
    $skill = Join-Path $testHome '.claude\skills\flowcraft\SKILL.md'
    Assert-True (Test-Path (Join-Path $commands 'produto.md')) 'instala os comandos Claude globalmente.'
    Assert-True (Test-Path $skill) 'instala a skill Claude globalmente.'
    Assert-True ((Get-Content -Raw (Join-Path $commands 'produto.md')) -notmatch '\$\{CLAUDE_PLUGIN_ROOT\}') 'resolve o caminho da skill nos comandos globais.'

    & node (Join-Path $root 'bin/flowcraft.js') uninstall --target claude --yes
    Assert-True (-not (Test-Path $commands)) 'remove os comandos globais.'
    Assert-True (-not (Test-Path (Split-Path $skill))) 'remove a skill global.'
    Write-Output 'PASS: testes da instalação CLI global'
} finally {
    $env:USERPROFILE = $previousUserProfile
    if (Test-Path -LiteralPath $testHome) { Remove-Item -LiteralPath $testHome -Recurse -Force }
}
