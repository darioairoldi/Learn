<#
.SYNOPSIS
    Discover, acquire, and publish an evidence-reviewed conference sample.
.EXAMPLE
    .\Invoke-EventIngestion.ps1 -ConfigPath .\events\ignite-2026\event.json -Phase Discover -DryRun
.EXAMPLE
    .\Invoke-EventIngestion.ps1 -ConfigPath .\events\ignite-2026\event.json -Phase Acquire -Take 3
#>
#requires -Version 7.2
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$ConfigPath,
    [string]$PublicRoot=(Join-Path $PSScriptRoot '..\..'),
    [ValidateSet('Discover','Acquire','Publish','All')][string]$Phase='All',
    [string]$RecapsPath,
    [ValidateRange(0,2147483647)][int]$Skip=0,
    [ValidateRange(1,2147483647)][int]$Take=50,
    [switch]$DryRun,
    [switch]$ConfirmLargeBatch,
    [switch]$ConfirmUnknownSite,
    [switch]$StyleApproved
)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'common.ps1')
$config=Get-Content -LiteralPath $ConfigPath -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
if (-not $config.id -or -not $config.seed -or -not $config.categories) { throw 'Event configuration requires id, seed, and categories.' }
if ($Take -gt 50 -and -not $ConfirmLargeBatch) { throw 'Confirm an unattended batch larger than 50.' }
if (([uri]$config.seed).Host -notmatch '^(build|ignite)\.microsoft\.com$' -and -not $ConfirmUnknownSite) { throw 'Confirm an unknown event site after reviewing its access policy.' }
if ($config.adapter -notmatch '^[a-z0-9-]+$') { throw 'Invalid adapter name.' }
$roots=Resolve-EventRepositoryRoots $PublicRoot -ReadOnly:$DryRun
$eventPrivate=Get-SafeEventPath $roots.private $config.output
$manifestPath=Join-Path $eventPrivate '_internal\manifest.json'
$previous=if(Test-Path -LiteralPath $manifestPath){Get-Content -LiteralPath $manifestPath -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable}
$request={param($Url,$Config,$Kind) Invoke-EventRequest $Url $Config $Kind}
if ($Phase -in 'Discover','Acquire','All' -or -not $previous) {
    if(-not $config.accessReviewed){throw 'Review anonymous access, robots rules, and terms before discovery.'}
    $adapter=Join-Path $PSScriptRoot "adapters\$($config.adapter).ps1"
    if(-not(Test-Path -LiteralPath $adapter)){throw 'No adapter exists for this configured data shape.'}
    . $adapter
    $discovery=& "Invoke-$($config.adapter)Discovery" $config $request
    $manifest=New-EventManifest $config $discovery.rows $previous $discovery.completeness
    $manifest.issues += $discovery.issues
} else {$manifest=$previous}
$selected=@($manifest.sessions | Where-Object { -not $_.unresolved } | Select-Object -Skip $Skip -First $Take)
if ($DryRun) {
    # Discovery may read pages; it never fetches assets or changes either root.
    return @{eventId=$config.id;phase=$Phase;selected=$selected.Count;completeness=$manifest.completeness;issues=$manifest.issues;dryRun=$true}
}
function Save-EventManifest {
    $durable=$manifest | ConvertTo-Json -Depth 50 | ConvertFrom-Json -AsHashtable
    foreach ($row in $durable.sessions) {
        $row.transcripts=@($row.transcripts | ForEach-Object {Get-PublicUrl $_})
        $row.decks=@($row.decks | ForEach-Object {Get-PublicUrl $_})
    }
    Write-AtomicText $manifestPath (ConvertTo-StableJson $durable)
}
if ($Phase -in 'Acquire','All') {
    foreach ($row in $selected) {
        Invoke-InternalAcquisition $roots $config $row $request
        Save-EventManifest
    }
}
if ($Phase -in 'Publish','All') {
    if(-not $RecapsPath){throw 'Publishing requires an internal reviewed recaps JSON file; run Acquire and prepare recaps first.'}
    $recapsFull=[IO.Path]::GetFullPath($RecapsPath)
    if(-not $recapsFull.StartsWith($roots.private+[IO.Path]::DirectorySeparatorChar,[StringComparison]::OrdinalIgnoreCase)){throw 'Recap drafts must be inside the authorized peer.'}
    Assert-NoLinkedAncestor $recapsFull
    $recaps=Get-Content -LiteralPath $recapsFull -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
    $stylePath=Join-Path (Split-Path ([IO.Path]::GetFullPath($ConfigPath)) -Parent) 'event-style.json'
    if(-not $StyleApproved){throw 'Inspect and approve one original title-card sample before the publish batch.'}
    Publish-EventRecaps $roots $config $manifest $recaps $selected -Checkpoint {Save-EventManifest}
    $cards=@($selected | Where-Object publishEligible)
    & (Join-Path $PSScriptRoot 'render-title-cards.ps1') -Rows $cards -PublicRoot $roots.public -EventPath $config.output -StylePath $stylePath
    Save-EventManifest
    $coverage=Publish-EventIndex $roots $config $manifest
}
Save-EventManifest
$log=@{eventId=$config.id;phase=$Phase;selected=$selected.Count;completeness=$manifest.completeness;issues=$manifest.issues;utc=[DateTime]::UtcNow.ToString('o')}
Write-AtomicText (Join-Path $eventPrivate ("_internal\logs\"+[guid]::NewGuid().ToString('N')+'.json')) ($log | ConvertTo-Json -Depth 30)
if($coverage){$coverage}else{$log}
