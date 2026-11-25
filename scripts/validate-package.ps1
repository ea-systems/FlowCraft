[CmdletBinding()]
param(
    [Parameter(Mandatory, Position = 0)]
    [string] $Root
)

$ErrorActionPreference = 'Stop'
$failures = [System.Collections.Generic.List[string]]::new()

function Add-Failure($File, $Message) {
    $failures.Add("${File}: $Message")
}

try {
    $rootItem = Get-Item -LiteralPath $Root -Force
    if (-not $rootItem.PSIsContainer -or $rootItem.PSProvider.Name -ne 'FileSystem') {
        throw 'Informe um diretorio do sistema de arquivos.'
    }
    $rootPath = $rootItem.FullName
} catch {
    [Console]::Error.WriteLine("${Root}: $($_.Exception.Message)")
    exit 1
}

$comparison = [StringComparison]::Ordinal
$comparer = [StringComparer]::Ordinal
if ([IO.Path]::DirectorySeparatorChar -eq '\') {
    $comparison = [StringComparison]::OrdinalIgnoreCase
    $comparer = [StringComparer]::OrdinalIgnoreCase
}
$files = [Collections.Generic.Dictionary[string, string]]::new($comparer)
$directories = [Collections.Generic.HashSet[string]]::new($comparer)

function Read-PackageTree($Directory, $Prefix) {
    foreach ($item in Get-ChildItem -LiteralPath $Directory -Force) {
        if ($Prefix -eq '' -and $item.Name -in @('.git', '.claude', '.codex')) { continue }
        $relative = "$Prefix$($item.Name)"
        if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            Add-Failure $relative 'link de sistema de arquivos; inclua uma copia local.'
        } elseif ($item.PSIsContainer) {
            [void] $directories.Add($relative)
            Read-PackageTree $item.FullName "$relative/"
        } else {
            $files[$relative] = $item.FullName
        }
    }
}

function Resolve-BundledPath($Directory, $Path, $Boundary) {
    $separators = [char[]] @('/', '\')
    $path = $Path.Replace('\', '/')
    $absolute = [IO.Path]::GetFullPath([IO.Path]::Combine($Directory, $path)).TrimEnd($separators)
    $base = $Boundary.TrimEnd($separators)
    if (-not $absolute.Equals($base, $comparison) -and
        -not $absolute.StartsWith($base + [IO.Path]::DirectorySeparatorChar, $comparison)) {
        throw 'caminho fora da pasta distribuida.'
    }
    return $absolute.Substring($rootPath.TrimEnd($separators).Length).TrimStart($separators).Replace('\', '/')
}

function Assert-ManifestSegments($Value, $File) {
    if ($Value -is [string]) {
        if ([Uri]::UnescapeDataString($Value) -match '(?:^|[/\\])\.\.(?:$|[/\\?#])') {
            Add-Failure $File "segmento '..' no manifesto: $Value"
        }
    } elseif ($Value -is [array]) {
        foreach ($entry in $Value) { Assert-ManifestSegments $entry $File }
    } elseif ($Value -is [pscustomobject]) {
        foreach ($property in $Value.PSObject.Properties) {
            Assert-ManifestSegments $property.Name $File
            Assert-ManifestSegments $property.Value $File
        }
    }
}

function Read-Manifest($File, $Adapter, $PathFields) {
    if (-not $files.ContainsKey($File)) { return }
    try {
        $json = Get-Content -LiteralPath $files[$File] -Raw -Encoding UTF8
        # ConvertFrom-Json accepts extensions. Restrict the input to strict JSON tokens.
        $tokens = '\A(?>(?>[ \t\r\n]+)|"(?:[^"\\\x00-\x1f]|\\(?:["\\/bfnrt]|u[0-9a-fA-F]{4}))*"(?:[ \t\r\n]*:)?|(?:-?(?:0|[1-9][0-9]*)(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?|true|false|null)(?=[ \t\r\n,}\]]|\z)|[{}\[\]]|,(?![ \t\r\n]*[}\]]))*\z'
        if ($json -cnotmatch '\A[ \t\r\n]*\{' -or
            -not [regex]::IsMatch($json, $tokens, [Text.RegularExpressions.RegexOptions]::None, [TimeSpan]::FromSeconds(2))) {
            throw 'esperado um objeto em JSON estrito.'
        }
        $manifest = ConvertFrom-Json -InputObject $json
    } catch {
        Add-Failure $File "JSON invalido: $($_.Exception.Message)"
        return
    }

    Assert-ManifestSegments $manifest $File
    if ($manifest.version -isnot [string] -or [string]::IsNullOrWhiteSpace($manifest.version)) {
        Add-Failure $File 'version ausente ou invalida.'
    }
    $adapterPath = Join-Path $rootPath $Adapter
    foreach ($field in $PathFields) {
        $paths = $manifest.$field
        if ($null -eq $paths -or @($paths).Count -eq 0) {
            Add-Failure $File "caminho obrigatorio ausente em '$field'."
            continue
        }
        foreach ($path in $paths) {
            try {
                if ($path -isnot [string] -or [string]::IsNullOrWhiteSpace($path) -or $path -match '^(?:[/\\]|[\w+.-]+:)') {
                    throw 'esperado um caminho relativo ao adaptador.'
                }
                $relative = Resolve-BundledPath $adapterPath ([Uri]::UnescapeDataString($path)) $adapterPath
                if (-not ($files.ContainsKey($relative) -or $directories.Contains($relative))) {
                    throw 'destino ausente.'
                }
            } catch {
                Add-Failure $File "caminho invalido em '$field' ($path): $($_.Exception.Message)"
            }
        }
    }
    return $manifest
}

function Get-MarkdownBody($Content) {
    $Content -replace '(?ms)^ {0,3}(?<fence>`{3,}|~{3,})[^\r\n]*\r?\n.*?(?:^ {0,3}\k<fence>[`~]*[ \t]*(?:\r?\n|\z)|\z)', '' -replace '(?s)<!--.*?(?:-->|\z)', ''
}

function Get-MarkdownAnchors($Content) {
    $anchors = [Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $body = Get-MarkdownBody $Content
    foreach ($heading in [regex]::Matches($body, '(?m)^ {0,3}(?:#{1,6}[ \t]+(?<title>[^\r\n]+)|(?<title>\S[^\r\n]*)\r?\n {0,3}(?:=+|-+)[ \t]*\r?$)')) {
        $title = $heading.Groups['title'].Value.Trim() -replace '[ \t]+#+$', ''
        $title = $title -replace '\[([^\]]+)\]\([^)]*\)', '$1' -replace '<[^>]+>', ''
        $slug = [Net.WebUtility]::HtmlDecode($title).ToLowerInvariant() -replace '[^\p{L}\p{M}\p{N} _-]', '' -replace ' ', '-'
        $anchor = $slug
        $suffix = 0
        while (-not $anchors.Add($anchor)) {
            $suffix++
            $anchor = "$slug-$suffix"
        }
    }
    foreach ($anchor in [regex]::Matches($body, '(?i)<[a-z][^>]*?\s(?:id|name)=["''](?<id>[^"'']+)["'']')) {
        [void] $anchors.Add($anchor.Groups['id'].Value)
    }
    return ,$anchors
}

function Test-MarkdownTarget($File, $Target, $Boundary, $BaseDirectory) {
    $Target = [Net.WebUtility]::HtmlDecode($Target.Trim('<', '>'))
    if ($File -eq 'README.md' -and $Target -cin @(
        'https://learn.chatgpt.com/docs/build-skills',
        'https://code.claude.com/docs/en/plugins/install'
    )) { return }

    try {
        $parts = $Target -split '#', 2
        $path = [Uri]::UnescapeDataString(($parts[0] -split '\?', 2)[0])
        if ($path -match '^(?:[/\\]|[a-z][a-z0-9+.-]*:)') {
            throw 'referencia externa onde se espera um destino interno.'
        }
        $relative = $File
        if ($path) { $relative = Resolve-BundledPath $BaseDirectory $path $Boundary }
        if ($relative -and -not ($files.ContainsKey($relative) -or $directories.Contains($relative))) {
            throw 'destino ausente.'
        }
        if ($parts.Count -eq 2 -and $parts[1] -and $relative -like '*.md' -and $files.ContainsKey($relative)) {
            if (-not $anchorCache.ContainsKey($relative)) {
                $anchorCache[$relative] = Get-MarkdownAnchors (Get-Content -LiteralPath $files[$relative] -Raw -Encoding UTF8)
            }
            $fragment = [Uri]::UnescapeDataString($parts[1])
            if (-not $anchorCache[$relative].Contains($fragment)) { throw 'ancora ausente.' }
        }
    } catch {
        Add-Failure $File "referencia '$Target': $($_.Exception.Message)"
    }
}

function Test-Markdown($File, $Content) {
    $baseDirectory = Split-Path -Parent $files[$File]
    $boundary = $rootPath
    if ($File -match '^(codex|claude)/') { $boundary = Join-Path $rootPath $Matches[1] }
    $body = Get-MarkdownBody $Content
    $definitions = @{}
    $destination = '<[^<>\r\n]*>|(?:\\[()]|[^\s()<>]|\((?:[^()\r\n]|\([^()\r\n]*\))*\))*'
    $definitionPattern = '(?m)^ {0,3}\[(?<id>[^\]\r\n]+)\]:[ \t]*(?:\r?\n[ \t]*)?(?<target>' + $destination + ')[^\r\n]*'
    foreach ($definition in [regex]::Matches($body, $definitionPattern)) {
        $id = $definition.Groups['id'].Value.Trim() -replace '\s+', ' '
        $definitions[$id] = $true
        Test-MarkdownTarget $File $definition.Groups['target'].Value $boundary $baseDirectory
    }
    $body = [regex]::Replace($body, $definitionPattern, '')

    # Ignore inline code while allowing it inside a link label.
    $linkPattern = '(?s)\\[!\[]|!?\[(?<label>(?:\\.|[^\[\]\\\r\n]|\[[^\]\r\n]*\])*)\](?:\(\s*(?<target>' +
        $destination + ')(?:\s+(?:"[^"]*"|''[^'']*''|\([^)]*\)))?\s*\)|\[(?<id>[^\]\r\n]*)\])|<(?<target>[a-zA-Z][a-zA-Z0-9+.-]+:[^\s<>]+)>|(?<ticks>`+).*?\k<ticks>(?!`)'
    foreach ($link in [regex]::Matches($body, $linkPattern)) {
        if ($link.Groups['target'].Success) {
            $target = $link.Groups['target'].Value -replace '\\([()])', '$1'
            Test-MarkdownTarget $File $target $boundary $baseDirectory
        } elseif ($link.Groups['id'].Success) {
            $id = $link.Groups['id'].Value
            if (-not $id) { $id = $link.Groups['label'].Value }
            $id = $id.Trim() -replace '\s+', ' '
            if (-not $definitions.ContainsKey($id)) {
                Add-Failure $File "definicao Markdown ausente: [$id]."
            }
        }
    }

    if ($File -like 'claude/commands/*.md') {
        foreach ($reference in [regex]::Matches($body, '\$\{CLAUDE_PLUGIN_ROOT\}/(?<path>[^`\s<>]+)')) {
            Test-MarkdownTarget $File $reference.Groups['path'].Value $boundary $boundary
        }
    }
}

try {
    Read-PackageTree $rootPath ''
    $codexManifest = 'codex/.codex-plugin/plugin.json'
    $claudeManifest = 'claude/.claude-plugin/plugin.json'
    $roles = @('manual-operacional.md', 'product-owner.md', 'projetista-novo.md', 'projetista-ajuste.md', 'designer-ui-ux-prototipador.md', 'coordenador.md', 'executor.md')
    $required = @('README.md', $codexManifest, $claudeManifest)
    $normativeFiles = @{}
    foreach ($role in $roles) {
        $required += "core/$role"
        $normativeFiles["core/$role"] = $role
    }
    foreach ($adapter in @('codex', 'claude')) {
        $skill = "$adapter/skills/framework-projeto"
        $required += "$skill/SKILL.md", "$skill/references/roteamento.md"
        foreach ($role in $roles) {
            $copy = "$skill/references/$role"
            $required += $copy
            $normativeFiles[$copy] = $role
        }
    }
    foreach ($command in @('negociar', 'projetar', 'ajustar', 'prototipar', 'coordenar', 'executar')) {
        $required += "claude/commands/$command.md"
    }
    foreach ($file in $required) {
        if (-not $files.ContainsKey($file)) { Add-Failure $file 'arquivo obrigatorio ausente.' }
    }

    $codex = Read-Manifest $codexManifest 'codex' @('skills')
    $claude = Read-Manifest $claudeManifest 'claude' @('skills', 'commands')
    if ($codex.version -and $claude.version -and $codex.version -cne $claude.version) {
        Add-Failure $claudeManifest "versao '$($claude.version)' diverge de '$($codex.version)' em $codexManifest."
    }

    $anchorCache = @{}
    foreach ($file in $files.Keys | Sort-Object) {
        try {
            $content = Get-Content -LiteralPath $files[$file] -Raw -Encoding UTF8
            if ($file -like '*.md') { Test-Markdown $file $content }
            $withoutExamples = $content
            $role = $normativeFiles[$file]
            if ($role) {
                $source = "core/$role"
                if ($file -eq $source) {
                    if ([string]::IsNullOrWhiteSpace($content)) { Add-Failure $file 'referencia normativa vazia.' }
                } elseif ($files.ContainsKey($source)) {
                    $canonical = Get-Content -LiteralPath $files[$source] -Raw -Encoding UTF8
                    if (($content -replace '\r\n', "`n") -cne ($canonical -replace '\r\n', "`n")) {
                        Add-Failure $file "copia normativa difere de $source."
                    }
                }
                # These expressions describe markers in the user's project.
                switch ($role) {
                    'projetista-ajuste.md' { $withoutExamples = $content -creplace '`[T]ODO`s cr\u00edticos', '' }
                    { $_ -in @('coordenador.md', 'executor.md') } { $withoutExamples = $content -creplace '`[T]ODO\(DV-XX\)`', '' }
                }
            }
            if ($withoutExamples -cmatch '\b([T]ODO|[T]BD)\b') {
                Add-Failure $file "placeholder '$($Matches[1])'."
            }
        } catch {
            Add-Failure $file "falha na leitura ou validacao: $($_.Exception.Message)"
        }
    }
} catch {
    Add-Failure $Root $_.Exception.Message
}

if ($failures.Count) {
    foreach ($failure in $failures) { [Console]::Error.WriteLine($failure) }
    exit 1
}

Write-Output "PASS: pacote valido em $rootPath"
exit 0
