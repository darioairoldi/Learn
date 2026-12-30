$ErrorActionPreference='Stop'
$root=[IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..\..'))
$files=@(
    '.github\prompts\90.00-learning-hub\learninghub-ingest-event-site.prompt.md'
    '.github\prompts\90.00-learning-hub\learninghub-analyze-build-conference-sessions.prompt.md'
    '.github\agents\90.00-learning-hub\event-ingestion.agent.md'
    '.github\agents\90.00-learning-hub\event-source-discovery.agent.md'
    '.github\skills\event-site-ingestion\SKILL.md'
)
$available=@('view','rg','apply_patch','powershell','task','ask_user','web_fetch','readPage','runPlaywrightCode')
foreach($relative in $files){
    $path=Join-Path $root $relative
    $text=Get-Content -LiteralPath $path -Raw -Encoding utf8
    $front=[regex]::Match($text,'(?s)\A---\r?\n(.*?)\r?\n---').Groups[1].Value
    foreach($field in 'description','domain'){if($front -notmatch "(?m)^${field}:"){throw "Missing $field in $relative."}}
    if($relative -notlike '*SKILL.md'){
        foreach($field in 'agent','tools','goal','scope','boundaries'){if($front -notmatch "(?m)^${field}:"){throw "Missing $field in $relative."}}
        $tools=[regex]::Match($front,'(?m)^tools:\s*\[([^\]]+)\]').Groups[1].Value -split ',\s*'
        if($tools.Count -lt 3 -or $tools.Count -gt 7){throw 'Tool budget violation.'}
        foreach($tool in $tools){if($tool -notin $available){throw "Unknown host tool $tool."}}
        if($front -match '(?m)^agent: plan' -and @($tools|Where-Object {$_ -in 'apply_patch','powershell','task'}).Count){throw 'Read-only discovery has write-capable tools.'}
    }
    foreach($link in [regex]::Matches($text,'\]\(([^)]+)\)')){
        $target=$link.Groups[1].Value
        if($target -notmatch '^[a-z]+:|^#' -and -not(Test-Path -LiteralPath (Join-Path (Split-Path $path -Parent) $target.Replace('/','\')))){throw "Broken customization reference: $target"}
    }
}
$old=Get-Content -LiteralPath (Join-Path $root $files[1]) -Raw
if($old -match 'ffmpeg|PREFER THE OFFICIAL POSTER|Skip sessions with neither'){throw 'Legacy contradictory policy survived.'}
Get-ChildItem (Join-Path $root 'scripts\event-ingestion') -Filter '*.ps1' -Recurse|ForEach-Object{
    $tokens=$null;$errors=$null
    [Management.Automation.Language.Parser]::ParseFile($_.FullName,[ref]$tokens,[ref]$errors)|Out-Null
    if($errors.Count){throw ($errors -join "`n")}
}
Write-Output 'PASS: customization fields, host tool alignment/counts, read-only discovery, local references, compatibility redirect, and PowerShell syntax.'
