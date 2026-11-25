[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidateSet('Codex', 'Claude', 'Both')]
    [string] $Target = 'Both',

    [Parameter(Position = 0)]
    [string] $ProjectPath = (Get-Location).Path,

    [switch] $Force
)

$ErrorActionPreference = 'Stop'

function Get-ExistingDirectory($Path, $Label) {
    try {
        $item = Get-Item -LiteralPath $Path -Force
        if (-not $item.PSIsContainer -or $item.PSProvider.Name -ne 'FileSystem') {
            throw "$Label não é uma pasta."
        }
        return $item.FullName
    } catch {
        throw "Não foi possível localizar $Label '$Path': $($_.Exception.Message)"
    }
}

function Install-Adapter($Source, $Destination, $Name) {
    if (Test-Path -LiteralPath $Destination -PathType Leaf) {
        throw "O destino do adaptador $Name é um arquivo: $Destination"
    }
    if ((Test-Path -LiteralPath $Destination) -and -not $Force) {
        throw "O destino do adaptador $Name já existe: $Destination. Use -Force para atualizar."
    }

    $parent = Split-Path -Parent $Destination
    if (-not (Test-Path -LiteralPath $parent)) {
        if ($PSCmdlet.ShouldProcess($parent, "Criar pasta pai do adaptador $Name")) {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
    }
    if ($PSCmdlet.ShouldProcess($Destination, "Instalar adaptador $Name")) {
        # Copy-Item -Recurse para uma pasta existente aninha a cópia (destino\nome-da-origem).
        # Com -Force, remove a instalação anterior do adaptador antes de copiar.
        if (Test-Path -LiteralPath $Destination) {
            Remove-Item -LiteralPath $Destination -Recurse -Force
        }
        Copy-Item -LiteralPath $Source -Destination $Destination -Recurse
        Write-Output "Instalado: $Name -> $Destination"
    }
}

$packageRoot = Get-ExistingDirectory (Join-Path $PSScriptRoot '..') 'raiz do pacote'
$projectRoot = Get-ExistingDirectory $ProjectPath 'projeto de destino'

if ($Target -in @('Codex', 'Both')) {
    Install-Adapter `
        (Join-Path $packageRoot 'codex\skills\framework-projeto') `
        (Join-Path $projectRoot '.agents\skills\framework-projeto') `
        'Codex'
}

if ($Target -in @('Claude', 'Both')) {
    $claudeDestination = Join-Path $projectRoot '.claude\plugins\framework-projeto'
    Install-Adapter `
        (Join-Path $packageRoot 'claude') `
        $claudeDestination `
        'Claude Code'
    Write-Output "Inicie o Claude Code com: claude --plugin-dir `"$claudeDestination`""
}

if ($WhatIfPreference) {
    Write-Output 'Simulação concluída; nenhum arquivo foi alterado.'
}
