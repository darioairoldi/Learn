function ConvertFrom-BuildSession {
    param([hashtable]$Session, [string]$Url, [hashtable]$Config)
    $speakers = @($Session.speakers | ForEach-Object {
        if ($_ -is [string]) { $_ } elseif ($_.fullName) { $_.fullName } elseif ($_.name) { $_.name }
    })
    if (-not $speakers.Count -and $Session.speakerNames) { $speakers = @($Session.speakerNames -split ',\s*') }
    return @{
        eventId=$Config.id; occurrenceId=$(if ($Session.sessionInstanceId) {$Session.sessionInstanceId} else {$Session.sessionId})
        code=$Session.sessionCode; canonicalUrl=$Url; title=$Session.title; speakers=$speakers
        startUtc=$Session.startDateTime; timeZone=$Config.timeZone
        durationMinutes=$(if ($Session.durationInMinutes) {$Session.durationInMinutes} else {$Session.durationMin})
        description=ConvertTo-PlainText $Session.description
        organizerSummary=ConvertTo-PlainText $Session.aiDescription
        track=[string]$Session.sessionType.displayValue; tags=@($Session.tags)
        transcripts=@(if ($Session.captionFileLink) {$Session.captionFileLink} elseif ($Session.transcriptUrl) {$Session.transcriptUrl})
        decks=@($Session.slideDeck | Where-Object { $_ -is [string] -and $_ })
    }
}

function Invoke-BuildDiscovery {
    param([hashtable]$Config, [scriptblock]$Request)
    $rows = [Collections.Generic.List[object]]::new()
    $issues = [Collections.Generic.List[object]]::new()
    $queue = [Collections.Generic.Queue[string]]::new()
    $queue.Enqueue($Config.seed)
    foreach ($source in $Config.catalogSeeds) { $queue.Enqueue($source) }
    $seen=@{}
    $limit=if($Config.discoveryLimit){[int]$Config.discoveryLimit}else{25}
    while ($queue.Count -and $seen.Count -lt $limit) {
        $url=$queue.Dequeue()
        if ($seen.ContainsKey($url)) { continue }
        $seen[$url]=$true
        try { $response=& $Request $url $Config page }
        catch { $issues.Add(@{source=Get-PublicUrl $url;reason='source-unavailable-or-gated'}); Write-Warning 'A Build discovery source is unavailable or gated.'; continue }
        $html=[Text.Encoding]::UTF8.GetString($response.bytes)
        $records = if($response.contentType -match 'json') {
            $data=ConvertFrom-Json -InputObject $html -AsHashtable
            if($data.sessions){@($data.sessions)} elseif($data -is [array]){@($data)} else {@($data)}
        } else {Get-EmbeddedRecords $html}
        $before=$rows.Count
        foreach ($session in $records) {
            if (-not $session.title) { continue }
            $source=if($session.canonicalUrl){$session.canonicalUrl} elseif($session.sessionUrl){$session.sessionUrl} elseif(([uri]$url).AbsolutePath -match '/sessions/[^/]+/?$'){$url} else {$null}
            if ($source) { $rows.Add((ConvertFrom-BuildSession $session $source $Config)) }
            else { $issues.Add(@{reason='record-without-observed-detail-url';code=$session.sessionCode}) }
        }
        if (([uri]$url).AbsolutePath -match '/sessions/[^/]+/?$' -and $rows.Count -eq $before) {
            $fallback=Get-SessionPageRecord $html $url $Config
            if ($fallback) { $rows.Add($fallback) }
            else { $issues.Add(@{source=Get-PublicUrl $url;reason='detail-without-usable-page-evidence'}) }
        }
        foreach($link in [regex]::Matches($html,'(?i)<(?:a|link)\b[^>]*href=["'']([^"'']+)["''][^>]*>')) {
            $candidate=[uri]::new([uri]$url,[Net.WebUtility]::HtmlDecode($link.Groups[1].Value))
            if($candidate.Host -eq ([uri]$Config.seed).Host -and $candidate.AbsolutePath -match '/sessions(?:/[^/]+)?/?$' -and -not $seen.ContainsKey($candidate.AbsoluteUri)){$queue.Enqueue($candidate.AbsoluteUri)}
        }
        if ($response.contentType -match 'json' -and $data.nextUrl) { $queue.Enqueue([uri]::new([uri]$url,$data.nextUrl).AbsoluteUri) }
        if($Config.detailOnly){break}
    }
    return @{rows=$rows.ToArray();issues=$issues.ToArray();completeness='partial'}
}
