$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot '..\repository-roots.ps1')
function Assert-Throws([scriptblock]$Action) {
    $threw = $false
    try { & $Action | Out-Null } catch { $threw = $true }
    if (-not $threw) { throw 'Expected a rejected root/configuration.' }
}
$temp = Join-Path ([IO.Path]::GetTempPath()) ('ingestion-roots-' + [guid]::NewGuid().ToString('N'))
$savedPeer = $env:LEARN_INTERNAL_FOLDER
$savedEnvironment = $env:LEARNHUB_ENVIRONMENT
$savedCanonical = $env:Repository__ExternalRepositoryFolders
$savedLegacy = $env:Repository__ExternalRepositories
try {
    $env:LEARN_INTERNAL_FOLDER = ''
    $env:LEARNHUB_ENVIRONMENT = 'Fixture'
    $env:Repository__ExternalRepositoryFolders = ''
    $env:Repository__ExternalRepositories = ''
    $public = Join-Path $temp 'public'
    $private = Join-Path $temp 'private'
    $lookup = Join-Path $temp 'lookup'
    foreach ($root in $public, $private, $lookup) { New-Item -ItemType Directory -Path $root -Force | Out-Null }
    [IO.File]::WriteAllText((Join-Path $public 'repository.metadata.yml'), "repository:`n  id: fixture/public`n  visibility: public`ninternal_peer:`n  id: fixture/private`n  default_relative_path: ../private`n")
    [IO.File]::WriteAllText((Join-Path $private 'repository.metadata.yml'), "repository:`n  id: fixture/private`n  visibility: private`n")
    $configPath = Join-Path $public 'appsettings.json'
    $entry = @{ path = '..\private'; description = 'private fixture' }
    foreach ($key in 'ExternalRepositoryFolders', 'ExternalRepositories') {
        [IO.File]::WriteAllText($configPath, (@{ Repository = @{ $key = @($entry) } } | ConvertTo-Json -Depth 6))
        $roots = Resolve-EventRepositoryRoots $public
        if ($roots.private -ne $private -or $roots.mirrors.Count -ne 1) { throw 'Alias resolution failed.' }
    }
    $dual = @{ Repository = @{ ExternalRepositoryFolders = @($entry); ExternalRepositories = @($entry) } }
    [IO.File]::WriteAllText($configPath, ($dual | ConvertTo-Json -Depth 6))
    Resolve-EventRepositoryRoots $public | Out-Null
    [IO.File]::WriteAllText((Join-Path $public 'appsettings.Fixture.user.json'), (@{ Repository = @{ ExternalRepositoryFolders = @($entry, @{path='../lookup'; description='lookup only'}) } } | ConvertTo-Json -Depth 6))
    $roots = Resolve-EventRepositoryRoots $public
    if ($roots.private -eq $lookup -or $roots.mirrors.Count -ne 2) { throw 'Lookup mirror became a write root or de-duplication failed.' }
    $dual.Repository.ExternalRepositories = @(@{path='../lookup'})
    [IO.File]::WriteAllText($configPath, ($dual | ConvertTo-Json -Depth 6))
    Assert-Throws { Resolve-EventRepositoryRoots $public }
    [IO.File]::WriteAllText($configPath, (@{Repository=@{ExternalRepositoryFolders=@(@{path='.'})}} | ConvertTo-Json -Depth 6))
    Assert-Throws { Resolve-EventRepositoryRoots $public }
    [IO.File]::WriteAllText($configPath, (@{Repository=@{ExternalRepositoryFolders=@($entry)}} | ConvertTo-Json -Depth 6))
    foreach ($declaration in @("repository:`n  id: fixture/private`n  visibility: public`n", "repository:`n  id: fixture/wrong`n  visibility: private`n")) {
        [IO.File]::WriteAllText((Join-Path $private 'repository.metadata.yml'), $declaration)
        Assert-Throws { Resolve-EventRepositoryRoots $public }
    }
    Remove-Item -LiteralPath (Join-Path $private 'repository.metadata.yml')
    Assert-Throws { Resolve-EventRepositoryRoots $public }
    if (@(Get-ChildItem $private -Filter '.ingestion-write-probe-*').Count) { throw 'Safety probe leaked.' }
    Write-Output 'PASS: canonical/legacy/dual migration, layer union, lookup-only mirrors, conflict/public/missing/mismatched rejection.'
} finally {
    $env:LEARN_INTERNAL_FOLDER = $savedPeer
    $env:LEARNHUB_ENVIRONMENT = $savedEnvironment
    $env:Repository__ExternalRepositoryFolders = $savedCanonical
    $env:Repository__ExternalRepositories = $savedLegacy
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force }
}
