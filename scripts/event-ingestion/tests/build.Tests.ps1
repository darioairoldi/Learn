$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot '..\common.ps1')
$roots=Resolve-EventRepositoryRoots (Join-Path $PSScriptRoot '..\..\..') -ReadOnly
$event='02.00-events/202606-build-2026'
$root=Get-SafeEventPath $roots.public $event
$baseline=Get-Content -LiteralPath (Join-Path (Get-SafeEventPath $roots.private $event) '_internal\build-regression-baseline.json') -Raw | ConvertFrom-Json -AsHashtable
if(@(Get-ChildItem $root -Filter summary.md -Recurse -File).Count -ne 211){throw 'Build reader paths were removed.'}
foreach($card in $baseline.cards){
    $file=Join-Path $root $card.path.Replace('/','\')
    if((Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $card.hash){throw 'An existing Build card changed.'}
}
foreach($session in $baseline.sessions){
    $file=Join-Path $root $session.path.Replace('/','\')
    if($session.path -notlike '*key01-microsoft-build-opening-keynote*' -and (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash -ne $session.hash){throw 'An unrelated Build summary changed.'}
}
$index=Get-Content (Join-Path $root 'readme.md') -Raw
$links=[regex]::Matches($index,'\]\(([^)#]+/summary\.md)\)')
if($links.Count -lt 221){throw 'Featured/category entries do not all have local detail links.'}
foreach($link in $links){if(-not(Test-Path -LiteralPath (Join-Path $root $link.Groups[1].Value.Replace('/','\')))){throw 'Broken local Build recap link.'}}
if($index -notmatch '181 matching transcripts' -or $index -notmatch 'provenance is \*\*unknown'){throw 'Historical coverage/provenance is inaccurate.'}
foreach($name in 'Christine Flora','Fernanda Herger','Stephen Simon','Jeremy Sinclair','Betsy Weber'){if(-not $index.Contains($name)){throw 'DEM375 credit is incomplete.'}}
$key=Get-Content (Join-Path $root '01-general-and-keynotes\key01-microsoft-build-opening-keynote\summary.md') -Raw
if($key -notmatch '\.png\)\r?\n\r?\n---'){throw 'KEY01 title card is still a setext heading.'}
if(@(Get-ChildItem $root -Directory|Where-Object {Test-Path (Join-Path $_.FullName 'metadata.yml')}).Count -ne 7){throw 'Category metadata is incomplete.'}
Write-Output 'PASS: 211 Build paths/cards preserved, unchanged summaries except KEY01 spacing, local links resolve, 181 holdings reported, DEM375 credits align, and seven category metadata files exist.'
