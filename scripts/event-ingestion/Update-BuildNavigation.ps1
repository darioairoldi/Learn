#requires -Version 7.2
[CmdletBinding()]
param([string]$PublicRoot=(Join-Path $PSScriptRoot '..\..'))
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'common.ps1')
$roots=Resolve-EventRepositoryRoots $PublicRoot
$event='02.00-events/202606-build-2026'
$root=Get-SafeEventPath $roots.public $event
$internal=Get-SafeEventPath $roots.private $event
$baselinePath=Join-Path $internal '_internal\build-regression-baseline.json'
$summaries=@(Get-ChildItem -LiteralPath $root -Filter summary.md -Recurse -File)
$cards=@(Get-ChildItem -LiteralPath $root -Filter '001.01-session-title.png' -Recurse -File)
$transcripts=0
$sessions=@{}
$baseline=@{sessions=@();cards=@();transcripts=0}
foreach($summary in $summaries){
    $relative=[IO.Path]::GetRelativePath($root,$summary.Directory.FullName).Replace('\','/')
    $raw=Get-Content -LiteralPath $summary.FullName -Raw -Encoding utf8
    $code=[regex]::Match($summary.Directory.Name,'^([a-z0-9]+(?:-r\d+)?)-').Groups[1].Value.ToUpperInvariant()
    if(-not $code -or $sessions.ContainsKey($code)){throw 'Existing Build folder cannot be matched uniquely.'}
    $speakerSection=[regex]::Match($raw,'(?ms)^## Speakers?\s*\r?\n(.*?)(?=^## |\z)').Groups[1].Value
    $speakers=@([regex]::Matches($speakerSection,'(?m)^-\s+\*\*([^*]+)\*\*') | ForEach-Object {$_.Groups[1].Value})
    $sessions[$code]=@{path="$relative/summary.md";slug=$summary.Directory.Name;speakers=$speakers}
    $baseline.sessions+=@{path="$relative/summary.md";hash=(Get-FileHash -LiteralPath $summary.FullName -Algorithm SHA256).Hash}
    if(Test-Path -LiteralPath (Join-Path (Get-SafeEventPath $internal $relative) 'transcript.txt')){$transcripts++}
}
foreach($card in $cards){$baseline.cards+=@{path=[IO.Path]::GetRelativePath($root,$card.FullName).Replace('\','/');hash=(Get-FileHash -LiteralPath $card.FullName -Algorithm SHA256).Hash}}
$baseline.transcripts=$transcripts
if(-not(Test-Path -LiteralPath $baselinePath)){
    if($summaries.Count -ne 211 -or $cards.Count -ne 211 -or $transcripts -ne 181){throw 'Build baseline differs from the reviewed 211 pages/cards and 181 transcripts.'}
    Write-AtomicText $baselinePath (ConvertTo-StableJson $baseline)
}
$indexPath=Join-Path $root 'readme.md'
$text=Get-Content -LiteralPath $indexPath -Raw -Encoding utf8
$text=$text.Replace('This page lists every **recorded** session — where a recording and transcript are available — grouped by category.',"This page lists **211 local session recaps**, grouped by category. The private mirror currently holds **181 matching transcripts**; the other 30 folders have no matching transcript there. Historical recap provenance is **unknown** unless independently verified: today's holdings don't prove which sources were used when a recap was written.")
$text=$text.Replace('Total recorded sessions: **211**.','Local session recaps: **211** (existing repeat folders preserved).')
$text=$text.Replace('title (linked to the on-demand page)','title (linked to the local recap; organizer links are separate)')
$text=[regex]::Replace($text,'\[([^\]]+)\]\(#([a-z0-9-]+)\)',[Text.RegularExpressions.MatchEvaluator]{
    param($match)
    $session=@($sessions.Values|Where-Object slug -eq $match.Groups[2].Value)
    if($session.Count -eq 1){return "[$($match.Groups[1].Value)]($($session[0].path))"}
    return $match.Value
})
$text=[regex]::Replace($text,'(?ms)^### ([A-Z0-9-]+): ([^\r\n]+)\r?\n(.*?)(?=^### |^## |\z)',[Text.RegularExpressions.MatchEvaluator]{
    param($match)
    $code=$match.Groups[1].Value
    if(-not $sessions.ContainsKey($code)){throw "No unique local recap for index entry $code."}
    $session=$sessions[$code]
    $body=$match.Groups[3].Value
    $credits=($session.speakers | ForEach-Object {ConvertTo-MarkdownText $_}) -join ', '
    $body=[regex]::Replace($body,'(?m)\*\*Speakers:\*\* [^\r\n]+',"**Speakers:** $credits")
    return "### [$code`: $($match.Groups[2].Value)]($($session.path))`n$body"
})
$text=[regex]::Replace($text,'\[([^\]]+)\]\((https://build\.microsoft\.com/en-US/sessions/([A-Z0-9-]+))\)',[Text.RegularExpressions.MatchEvaluator]{
    param($match)
    $label=$match.Groups[1].Value
    $code=$match.Groups[3].Value
    if($label -eq 'Watch on-demand' -or -not $sessions.ContainsKey($code)){return $match.Value}
    return "[$label]($($sessions[$code].path)) · [Organizer]($($match.Groups[2].Value))"
})
$text=$text.Replace('Each links to its full entry below.','Each session title opens its local recap; organizer links remain separate.')
Write-AtomicText $indexPath $text
$keynote=Join-Path $root '01-general-and-keynotes\key01-microsoft-build-opening-keynote\summary.md'
$keyText=Get-Content -LiteralPath $keynote -Raw -Encoding utf8
Write-AtomicText $keynote ($keyText -replace '(\!\[[^\]]*\]\(images/001\.01-session-title\.png\))\r?\n---',('$1'+"`n`n---"))
$categories=@(
    @{path='01-general-and-keynotes';label='General and keynotes';icon='bi-mic'}
    @{path='02-agents-and-apps';label='Agents and apps';icon='bi-robot'}
    @{path='03-cloud-platform-and-data';label='Cloud platform and data';icon='bi-cloud'}
    @{path='04-developer-tools-and-frameworks';label='Developer tools and frameworks';icon='bi-tools'}
    @{path='05-windows';label='Windows';icon='bi-window'}
    @{path='06-working-with-models';label='Working with models';icon='bi-cpu'}
    @{path='07-responsible-ai';label='Responsible AI';icon='bi-shield-check'}
)
$order=0
foreach($category in $categories){
    $folder=Get-SafeEventPath $root $category.path
    if(-not(Test-Path -LiteralPath $folder)){throw "Build category $($category.path) is missing."}
    $order++
    Write-AtomicText (Join-Path $folder 'metadata.yml') "label: $($category.label|ConvertTo-Json -Compress)`nicon: $($category.icon|ConvertTo-Json -Compress)`norder: $order`n"
}
Write-AtomicText (Join-Path $internal '_internal\build-coverage.json') (ConvertTo-StableJson @{publishedRecaps=211;validatedSamePathTranscripts=$transcripts;recapProvenance='unknown';repeatIdentity='historically unresolved; no folders removed'})
Write-Output 'Build navigation updated without regenerating summaries/cards; baseline retained internally.'
