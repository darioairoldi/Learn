<#
.SYNOPSIS
    Compatibility entry point for original Build session title cards.
.DESCRIPTION
    Reads existing summaries, delegates one batch to the shared renderer,
    updates legacy image references, and preserves the KeepOld option.
#>
#requires -Version 7.2
[CmdletBinding()]
param(
    [string]$Root=(Join-Path $PSScriptRoot '..\02.00-events\202606-build-2026'),
    [string]$Folder,
    [switch]$KeepOld
)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'event-ingestion\common.ps1')
$rootFull=[IO.Path]::GetFullPath($Root)
$summaries=if($Folder){@(Get-Item -LiteralPath (Join-Path $Folder 'summary.md'))}else{@(Get-ChildItem -LiteralPath $rootFull -Filter summary.md -Recurse -File)}
$rows=@(
    foreach($summary in $summaries){
        $raw=Get-Content -LiteralPath $summary.FullName -Raw -Encoding utf8
        $heading=[regex]::Match($raw,'(?m)^#\s+(.+)$').Groups[1].Value.Trim()
        $match=[regex]::Match($heading,'^([A-Za-z0-9.\-]+):\s*(.+)$')
        $section=[regex]::Match($raw,'(?ms)^##\s+(?:🎤\s+)?Speakers?\s*\r?\n(.*?)(?=^## |\z)').Groups[1].Value
        $names=@([regex]::Matches($section,'(?m)^-\s+\*\*([^*]+)\*\*') | ForEach-Object {$_.Groups[1].Value})
        if(-not $names.Count){$names=@([regex]::Matches($section,'(?m)^-\s+([^\r\n]+)') | ForEach-Object {$_.Groups[1].Value})}
        @{
            code=$(if($match.Success){$match.Groups[1].Value}else{($summary.Directory.Name -split '-')[0].ToUpperInvariant()})
            title=$(if($match.Success){$match.Groups[2].Value}else{$heading})
            speakers=$names;path=[IO.Path]::GetRelativePath((Split-Path $rootFull -Parent),$summary.Directory.FullName).Replace('\','/')
            summary=$summary.FullName;raw=$raw
        }
    }
)
& (Join-Path $PSScriptRoot 'event-ingestion\render-title-cards.ps1') -Rows $rows -PublicRoot (Split-Path (Split-Path $rootFull -Parent) -Parent) -EventPath (Split-Path (Split-Path $rootFull -Parent) -Leaf) -StylePath (Join-Path $PSScriptRoot 'event-ingestion\events\build-2026\event-style.json')
foreach($row in $rows){
    $updated=$row.raw -replace 'images/001\.01-session-title\.jpe?g','images/001.01-session-title.png'
    $updated=$updated -replace '!\[alt text\]\(image\.png\)',"![Original session title card](images/001.01-session-title.png)"
    Write-AtomicText $row.summary $updated
    if(-not $KeepOld){
        foreach($name in '001.01-session-title.jpg','001.01-session-title.jpeg'){
            $old=Join-Path (Split-Path $row.summary -Parent) "images\$name"
            if(Test-Path -LiteralPath $old){Remove-Item -LiteralPath $old -Force}
        }
        $stray=Join-Path (Split-Path $row.summary -Parent) 'image.png'
        if((Test-Path -LiteralPath $stray) -and $row.raw -match '!\[alt text\]\(image\.png\)'){Remove-Item -LiteralPath $stray -Force}
    }
}
