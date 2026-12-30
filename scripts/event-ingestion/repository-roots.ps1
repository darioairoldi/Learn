#requires -Version 7.2
function Get-RepositoryDeclaration {
    param([string]$Root)
    $file = Join-Path $Root 'repository.metadata.yml'
    if (-not (Test-Path -LiteralPath $file -PathType Leaf)) { throw 'Repository declaration is missing.' }
    $text = Get-Content -LiteralPath $file -Raw -Encoding utf8
    $repo = [regex]::Match($text, '(?ms)^repository:\s*\r?\n(?<body>(?:[ \t]+[^\r\n]*\r?\n|[ \t]*\r?\n)+)')
    $id = [regex]::Match($repo.Groups['body'].Value, '(?m)^  id:\s*([^\r\n#]+)').Groups[1].Value.Trim().Trim('"', "'")
    $visibility = [regex]::Match($repo.Groups['body'].Value, '(?m)^  visibility:\s*(public|private)\s*(?:#.*)?$').Groups[1].Value
    if (-not $id -or -not $visibility) { throw 'Repository identity or visibility is missing or invalid.' }
    $peer = [regex]::Match($text, '(?ms)^internal_peer:\s*\r?\n(?<body>(?:[ \t]+[^\r\n]*\r?\n|[ \t]*\r?\n)+)').Groups['body'].Value
    $result = @{ id = $id; visibility = $visibility }
    foreach ($key in 'id', 'path_env', 'default_relative_path') {
        $result["peer_$key"] = [regex]::Match($peer, "(?m)^  ${key}:\s*([^\r\n#]+)").Groups[1].Value.Trim().Trim('"', "'")
    }
    return $result
}

function Get-SafeFullPath {
    param([string]$Base, [string]$Path)
    $expanded = [Environment]::ExpandEnvironmentVariables($Path)
    return [IO.Path]::GetFullPath($expanded, $Base).TrimEnd([IO.Path]::DirectorySeparatorChar)
}

function Assert-NoLinkedAncestor {
    param([string]$Path)
    $current = $Path
    while ($current) {
        if (Test-Path -LiteralPath $current) {
            if ((Get-Item -LiteralPath $current -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
                throw 'Linked repository/output paths are not supported; use a physical path.'
            }
        }
        $parent = Split-Path $current -Parent
        if ($parent -eq $current) { break }
        $current = $parent
    }
}

function Get-ConfiguredMirrors {
    param([string]$PublicRoot)
    $environment = $env:LEARNHUB_ENVIRONMENT
    if (-not $environment) { $environment = $env:DOTNET_ENVIRONMENT }
    if (-not $environment) { $environment = 'Production' }
    if ($environment -notmatch '^[a-zA-Z0-9_-]+$') { throw 'Invalid environment name.' }
    $layers = @()
    foreach ($name in 'appsettings.json', "appsettings.$environment.json", 'appsettings.user.json', "appsettings.$environment.user.json") {
        $file = Join-Path $PublicRoot $name
        if (Test-Path -LiteralPath $file) {
            $data = Get-Content -LiteralPath $file -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
            if ($data.Repository) { $layers += ,$data.Repository }
        }
    }
    $envLayer = @{}
    foreach ($key in 'ExternalRepositoryFolders', 'ExternalRepositories') {
        $value = [Environment]::GetEnvironmentVariable("Repository__$key")
        if ($value) { $envLayer[$key] = ConvertFrom-Json -InputObject $value -AsHashtable }
    }
    if ($envLayer.Count) { $layers += ,$envLayer }
    $entries = [Collections.Generic.List[object]]::new()
    foreach ($layer in $layers) {
        $normalized = @{}
        foreach ($key in 'ExternalRepositoryFolders', 'ExternalRepositories') {
            if ($layer.ContainsKey($key)) {
                $normalized[$key] = @(
                    foreach ($entry in $layer[$key]) {
                        if ($entry -isnot [Collections.IDictionary] -or -not $entry.path) { throw 'Mirror entries require a path.' }
                        @{ path = Get-SafeFullPath $PublicRoot $entry.path; description = [string]$entry.description }
                    }
                )
            }
        }
        if ($normalized.ContainsKey('ExternalRepositoryFolders') -and $normalized.ContainsKey('ExternalRepositories')) {
            $a = $normalized.ExternalRepositoryFolders | ConvertTo-Json -Depth 5 -Compress
            $b = $normalized.ExternalRepositories | ConvertTo-Json -Depth 5 -Compress
            if ($a -cne $b) { throw 'Mirror migration conflict: canonical and legacy entries differ in one layer.' }
        }
        $selected = if ($normalized.ContainsKey('ExternalRepositoryFolders')) { $normalized.ExternalRepositoryFolders } else { $normalized.ExternalRepositories }
        foreach ($entry in $selected) {
            $old = @($entries | Where-Object { $_.path -eq $entry.path })
            foreach ($item in $old) { [void]$entries.Remove($item) }
            $entries.Add($entry)
        }
    }
    if (-not $entries.Count) {
        $entries.Add(@{ path = Get-SafeFullPath $PublicRoot '..\Learn.internal'; description = 'internal repository' })
    }
    return ,$entries.ToArray()
}

function Resolve-EventRepositoryRoots {
    param([string]$PublicRoot, [switch]$ReadOnly)
    $public = Get-SafeFullPath (Get-Location).Path $PublicRoot
    Assert-NoLinkedAncestor $public
    $declaration = Get-RepositoryDeclaration $public
    if ($declaration.visibility -ne 'public' -or -not $declaration.peer_id) { throw 'Ingestion requires a public repository with an authorized internal peer.' }
    $peerPath = if ($declaration.peer_path_env) { [Environment]::GetEnvironmentVariable($declaration.peer_path_env) }
    if (-not $peerPath) { $peerPath = $declaration.peer_default_relative_path }
    if (-not $peerPath) { throw 'Authorized peer location is not declared.' }
    $private = Get-SafeFullPath $public $peerPath
    Assert-NoLinkedAncestor $private
    $separator = [IO.Path]::DirectorySeparatorChar
    if ($private -eq $public -or $private.StartsWith("$public$separator", [StringComparison]::OrdinalIgnoreCase) -or
        $public.StartsWith("$private$separator", [StringComparison]::OrdinalIgnoreCase)) { throw 'Public and private roots must be separate, non-nested directories.' }
    if (-not (Test-Path -LiteralPath $private -PathType Container)) { throw 'Authorized private peer is unavailable.' }
    $peer = Get-RepositoryDeclaration $private
    if ($peer.visibility -ne 'private' -or $peer.id -ne $declaration.peer_id) { throw 'Write root is public or its identity does not match the authorized peer.' }
    $mirrors = Get-ConfiguredMirrors $public
    foreach ($mirror in $mirrors) {
        Assert-NoLinkedAncestor $mirror.path
        if ($mirror.path -eq $public -or $mirror.path.StartsWith("$public$separator", [StringComparison]::OrdinalIgnoreCase)) {
            throw 'A configured mirror aliases the public content root.'
        }
    }
    if (-not $ReadOnly) {
        $probe = Join-Path $private ('.ingestion-write-probe-' + [guid]::NewGuid().ToString('N'))
        try { [IO.File]::WriteAllText($probe, '') }
        catch { throw 'Authorized private root is not writable.' }
        finally { if (Test-Path -LiteralPath $probe) { Remove-Item -LiteralPath $probe -Force } }
    }
    return @{ public = $public; private = $private; mirrors = $mirrors }
}
