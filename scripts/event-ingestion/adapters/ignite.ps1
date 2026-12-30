function ConvertFrom-IgniteSession {
    param([hashtable]$Session, [string]$Url, [hashtable]$Config)
    $speakers = @()
    if ($Session.speakerNames) { $speakers = @($Session.speakerNames -split ',\s*' | Where-Object { $_ }) }
    $decks = @()
    foreach ($deck in @($Session.slideDeck)) {
        if ($deck -is [string] -and $deck) { $decks += $deck.Replace('\/','/') }
        elseif ($deck.url) { $decks += $deck.url.Replace('\/','/') }
    }
    $occurrence = if ($Session.sessionInstanceId) { $Session.sessionInstanceId } else { $Session.sessionId }
    return @{
        eventId=$Config.id; occurrenceId=$occurrence; code=$Session.sessionCode
        canonicalUrl=$Url; title=$Session.title; speakers=$speakers
        startUtc=$Session.startDateTime; timeZone=$Config.timeZone; durationMinutes=$Session.durationInMinutes
        description=ConvertTo-PlainText ([string]$Session.description).Replace('\/','/')
        organizerSummary=ConvertTo-PlainText ([string]$Session.aiDescription).Replace('\/','/')
        track=[string]$Session.sessionType.displayValue; tags=@($Session.tags)
        transcripts=@(if ($Session.captionFileLink) { $Session.captionFileLink.Replace('\/','/') }); decks=$decks
    }
}

function Invoke-IgniteDiscovery {
    param([hashtable]$Config, [scriptblock]$Request)
    $queue = [Collections.Generic.Queue[string]]::new()
    $queue.Enqueue($Config.seed)
    foreach ($seed in $Config.catalogSeeds) { $queue.Enqueue($seed) }
    $visited = @{}
    $rows = [Collections.Generic.List[object]]::new()
    $issues = [Collections.Generic.List[object]]::new()
    $limit = if ($Config.discoveryLimit) { [int]$Config.discoveryLimit } else { 25 }
    while ($queue.Count -and $visited.Count -lt $limit) {
        $url = $queue.Dequeue()
        if ($visited.ContainsKey($url)) { continue }
        $visited[$url]=$true
        try { $response = & $Request $url $Config page }
        catch {
            $issues.Add(@{source=Get-PublicUrl $url; reason='source-unavailable-or-gated'})
            Write-Warning 'A discovery source is unavailable or gated.'
            continue
        }
        $html=[Text.Encoding]::UTF8.GetString($response.bytes)
        $detail = ([uri]$url).AbsolutePath -match '/sessions/[^/]+/?$'
        $canonical=[regex]::Match($html,'(?i)<meta[^>]+property=["'']og:url["''][^>]+content=["'']([^"'']+)').Groups[1].Value
        $before=$rows.Count
        foreach ($session in (Get-EmbeddedRecords $html)) {
            $source = if ($detail) { if ($canonical) {$canonical} else {$url} } elseif ($session.sessionInstanceId) {
                # This site's instance identifier, not its display code, is the observed detail-route suffix.
                "https://ignite.microsoft.com/$($Config.locale)/sessions/$($session.sessionInstanceId)"
            } else { $null }
            if ($source) { $rows.Add((ConvertFrom-IgniteSession $session $source $Config)) }
        }
        if ($detail -and $rows.Count -eq $before) {
            $fallback=Get-SessionPageRecord $html $url $Config
            if ($fallback) { $rows.Add($fallback) }
            else { $issues.Add(@{source=Get-PublicUrl $url;reason='detail-without-usable-page-evidence'}) }
        }
        foreach ($link in [regex]::Matches($html,'(?i)<a\b[^>]*href=["'']([^"'']+)["''][^>]*>')) {
            $candidate = [uri]::new([uri]$url, [Net.WebUtility]::HtmlDecode($link.Groups[1].Value))
            if ($candidate.Host -eq ([uri]$Config.seed).Host -and $candidate.AbsolutePath -match '/sessions(?:/[^/]+)?/?$' -and -not $visited.ContainsKey($candidate.AbsoluteUri)) {
                $queue.Enqueue($candidate.AbsoluteUri)
            }
        }
        if ($detail -and $Config.detailOnly) { break }
    }
    return @{rows=$rows.ToArray(); issues=$issues.ToArray(); completeness='partial'}
}
