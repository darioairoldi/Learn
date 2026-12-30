#requires -Version 7.2
. (Join-Path $PSScriptRoot 'repository-roots.ps1')

function ConvertTo-StableJson($Value) {
    function Sort-JsonValue($InputValue) {
        if ($InputValue -is [Collections.IDictionary]) {
            $ordered=[ordered]@{}
            foreach($key in ($InputValue.Keys | Sort-Object)){ $ordered[$key]=Sort-JsonValue $InputValue[$key] }
            return $ordered
        }
        if ($InputValue -is [array]) { return ,@($InputValue | ForEach-Object {Sort-JsonValue $_}) }
        return $InputValue
    }
    $sorted=Sort-JsonValue $Value
    return ConvertTo-Json -InputObject $sorted -Depth 100 -Compress
}

function Get-ContentHash([string]$Text) {
    return [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($Text))).ToLowerInvariant()
}

function Write-AtomicText([string]$Path, [string]$Text) {
    Assert-NoLinkedAncestor $Path
    if ((Test-Path -LiteralPath $Path) -and [IO.File]::ReadAllText($Path) -ceq $Text) { return }
    [IO.Directory]::CreateDirectory((Split-Path $Path -Parent)) | Out-Null
    $temp = "$Path.$([guid]::NewGuid().ToString('N')).tmp"
    try {
        [IO.File]::WriteAllText($temp, $Text, [Text.UTF8Encoding]::new($false))
        for($attempt=0;$attempt -lt 4;$attempt++){
            try{[IO.File]::Move($temp,$Path,$true);break}
            catch [IO.IOException],[UnauthorizedAccessException]{
                if($attempt -eq 3){throw}
                Start-Sleep -Milliseconds 150
            }
        }
    } finally { if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Force } }
}

function ConvertTo-PlainText([string]$Html) {
    $text = $Html -replace '(?is)<(script|style)\b.*?</\1>', ''
    $text = $text -replace '(?i)<br\s*/?>|</p>|</li>', "`n"
    return [Net.WebUtility]::HtmlDecode(($text -replace '<[^>]+>', '')).Trim()
}

function ConvertTo-AsciiSlug([string]$Text) {
    $normalized = $Text.Normalize([Text.NormalizationForm]::FormD) -replace '\p{M}', ''
    $slug = ($normalized.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
    if (-not $slug) { $slug = 'session' }
    return $slug.Substring(0, [Math]::Min(100, $slug.Length)).TrimEnd('-')
}

function Get-PublicUrl([string]$Url) {
    $uri = [uri]$Url
    if (-not $uri.IsAbsoluteUri -or $uri.Scheme -ne 'https' -or $uri.UserInfo) { throw 'Expected an anonymous HTTPS source URL.' }
    return $uri.GetLeftPart([UriPartial]::Path)
}

function Invoke-EventRequest {
    param([string]$Url, [hashtable]$Config, [ValidateSet('page','transcript','deck')][string]$Kind = 'page')
    $uri = [uri]$Url
    if ($uri.Scheme -ne 'https' -or $uri.UserInfo -or $uri.Host -notin $Config.allowedHosts) { throw 'Request host/scheme is not approved.' }
    if ($uri.AbsolutePath -match '(?i)thumbnail|/embed/|/player|HIGHMP4|LOWMP4|\.m3u8|\.mp4|\.mpd|\.jpg|\.png') { throw 'Media/image requests are prohibited.' }
    if ($uri.AbsolutePath -match '(?i)/video/' -and -not ($Kind -eq 'transcript' -and $uri.AbsolutePath -match '/asset/Transcript/')) { throw 'Video requests are prohibited.' }
    if (-not $Config.accessReviewed) { throw 'Review anonymous access, robots rules, and terms before requests.' }
    $handler = [Net.Http.HttpClientHandler]::new()
    $handler.AllowAutoRedirect = $false
    $handler.UseCookies = $false
    $client = [Net.Http.HttpClient]::new($handler)
    $client.Timeout = [TimeSpan]::FromSeconds(45)
    $client.DefaultRequestHeaders.UserAgent.ParseAdd('LearnHubEventIngestion/1.0')
    try {
        for ($attempt = 0; $attempt -lt 3; $attempt++) {
            $response = $client.GetAsync($uri, [Net.Http.HttpCompletionOption]::ResponseHeadersRead).GetAwaiter().GetResult()
            try {
                $status = [int]$response.StatusCode
                if ($status -in 429,503) {
                    if ($attempt -eq 2) { throw 'Source remained throttled after bounded retries.' }
                    $seconds = 2 * [Math]::Pow(2, $attempt)
                    if ($response.Headers.RetryAfter.Delta) { $seconds = [Math]::Max($seconds, $response.Headers.RetryAfter.Delta.TotalSeconds) }
                    Start-Sleep -Seconds ([Math]::Min(60, $seconds))
                    continue
                }
                if ($status -ge 300 -and $status -lt 400) { throw 'restricted: redirect requires source review; no redirect was followed.' }
                if ($status -in 401,403) { throw 'restricted: source requires access not available anonymously.' }
                if (-not $response.IsSuccessStatusCode) { throw "Source HTTP status $status." }
                $limit = if ($Kind -eq 'page') { 16MB } else { 64MB }
                if ($response.Content.Headers.ContentLength -gt $limit) { throw 'Source exceeds the bounded download size.' }
                $stream = $response.Content.ReadAsStream()
                $buffer = [byte[]]::new(65536)
                $memory = [IO.MemoryStream]::new()
                try {
                    while (($read = $stream.Read($buffer,0,$buffer.Length)) -gt 0) {
                        if ($memory.Length + $read -gt $limit) { throw 'Source exceeds the bounded download size.' }
                        $memory.Write($buffer,0,$read)
                    }
                    return @{ bytes = $memory.ToArray(); contentType = [string]$response.Content.Headers.ContentType.MediaType; status = $status }
                } finally { $stream.Dispose(); $memory.Dispose() }
            } finally { $response.Dispose() }
        }
    } finally { $client.Dispose(); $handler.Dispose() }
}

function Get-EmbeddedRecords([string]$Html) {
    $records = [Collections.Generic.List[object]]::new()
    function Visit-EventObject($Value) {
        if ($Value -is [Collections.IDictionary]) {
            if ($Value.title -and ($Value.sessionId -or $Value.sessionCode)) { $records.Add($Value); return }
            foreach ($child in $Value.Values) { Visit-EventObject $child }
        } elseif ($Value -is [array]) { foreach ($child in $Value) { Visit-EventObject $child } }
    }
    foreach ($script in [regex]::Matches($Html, '(?is)<script\b[^>]*type=["'']application/(?:ld\+)?json["''][^>]*>(.*?)</script>')) {
        $data = ConvertFrom-Json -InputObject $script.Groups[1].Value -AsHashtable -Depth 100
        Visit-EventObject $data
    }
    return ,$records.ToArray()
}

function Get-SessionPageRecord([string]$Html, [string]$Url, [hashtable]$Config) {
    if (([uri]$Url).AbsolutePath -notmatch '/sessions/[^/]+/?$') { return }
    function Get-PageMeta([string]$Name) {
        foreach ($tag in [regex]::Matches($Html, '(?is)<meta\b[^>]*>')) {
            if ($tag.Value -match ('(?i)(?:name|property)\s*=\s*["'']' + [regex]::Escape($Name) + '["'']')) {
                $content=[regex]::Match($tag.Value, '(?is)\bcontent\s*=\s*["''](.*?)["'']').Groups[1].Value
                return ConvertTo-PlainText $content
            }
        }
    }
    $title=ConvertTo-PlainText ([regex]::Match($Html, '(?is)<h1\b[^>]*>(.*?)</h1>').Groups[1].Value)
    if (-not $title) { $title=Get-PageMeta 'og:title' }
    if (-not $title) { $title=ConvertTo-PlainText ([regex]::Match($Html, '(?is)<title\b[^>]*>(.*?)</title>').Groups[1].Value) }
    $description=Get-PageMeta 'description'
    if (-not $description) { $description=Get-PageMeta 'og:description' }
    if (-not $title -or -not $description) { return }
    return @{
        eventId=$Config.id; occurrenceId=$null; code=$null; canonicalUrl=$Url
        title=$title; speakers=@(); description=$description; organizerSummary=''
        track=''; transcripts=@(); decks=@(); tags=@(); timeZone=$Config.timeZone
    }
}

function New-EventManifest {
    param([hashtable]$Config, [array]$Rows, [hashtable]$Previous, [string]$Completeness)
    $sessions = [Collections.Generic.List[object]]::new()
    $issues = [Collections.Generic.List[object]]::new()
    $seen = @{}
    $paths = @{}
    $old = @{}
    if ($Previous) {
        if ($Previous.eventId -ne $Config.id) { throw 'Existing manifest belongs to another event.' }
        foreach ($row in $Previous.sessions) { $old[$row.identity] = $row; $paths[$row.path] = $row.identity }
    }
    foreach ($row in ($Rows | Sort-Object canonicalUrl, occurrenceId)) {
        if ($row.startUtc -is [DateTime] -or $row.startUtc -is [DateTimeOffset]) { $row.startUtc=$row.startUtc.ToString('o') }
        $identity = "$($Config.id):" + $(if ($row.occurrenceId) { $row.occurrenceId } else { Get-PublicUrl $row.canonicalUrl })
        $row.identity = $identity
        $row.canonicalUrl = Get-PublicUrl $row.canonicalUrl
        $evidence = (ConvertTo-PlainText "$($row.description) $($row.organizerSummary)").Trim()
        if ($evidence.Length -lt 40 -or (($evidence -split '\s+').Count -lt 8)) {
            $issues.Add(@{identity=$identity; reason='insufficient-page-evidence'})
            continue
        }
        $row.sourceHash = Get-ContentHash (ConvertTo-StableJson @{title=$row.title; speakers=$row.speakers; description=$row.description; organizerSummary=$row.organizerSummary})
        if ($seen.ContainsKey($identity)) {
            if ($seen[$identity].sourceHash -ne $row.sourceHash) {
                $seen[$identity].unresolved = $true
                $issues.Add(@{identity=$identity; reason='conflicting-source-evidence'})
            }
            continue
        }
        $category = @($Config.categories | Where-Object { $row.track -match $_.match -or $row.code -match $_.codeMatch } | Select-Object -First 1)
        if (-not $category.Count) { $category = @($Config.categories[-1]) }
        $row.category = $category[0].path
        $row.path = "$($row.category)/$(ConvertTo-AsciiSlug "$($row.code) $($row.title)")"
        if ($old.ContainsKey($identity)) {
            $row.path = $old[$identity].path
            $row.category = ($row.path -split '/')[0]
            foreach ($key in 'assets','recapBasis','recapHash','cardHash','cardOutputHash','summaryOutputHash','pendingSummaryHash') {
                if ($old[$identity].ContainsKey($key)) { $row[$key] = $old[$identity][$key] }
            }
        } elseif ($paths.ContainsKey($row.path)) {
            $row.path += '-' + (Get-ContentHash $identity).Substring(0,8)
        }
        if ($paths.ContainsKey($row.path) -and $paths[$row.path] -ne $identity) { throw 'Unresolved stable path collision.' }
        $paths[$row.path] = $identity
        $seen[$identity] = $row
        $sessions.Add($row)
    }
    if ($Previous) {
        foreach ($row in $Previous.sessions) {
            if (-not $seen.ContainsKey($row.identity)) {
                $sessions.Add($row)
                $issues.Add(@{identity=$row.identity; reason='not-observed-in-this-discovery; preserved'})
            }
        }
    }
    return @{schema='event-manifest/v1'; eventId=$Config.id; completeness=$Completeness; sessions=@($sessions | Sort-Object identity); issues=$issues.ToArray()}
}

function Get-AssetContent {
    param([byte[]]$Bytes, [ValidateSet('transcript','deck')][string]$Kind, [string]$ContentType)
    if ($ContentType -match 'html' -or [Text.Encoding]::UTF8.GetString($Bytes,0,[Math]::Min(256,$Bytes.Length)) -match '(?i)<!doctype html|<html|<form') {
        throw 'restricted: response is an HTML/login page.'
    }
    if ($Bytes.Length -lt 8) { throw 'Empty or truncated asset.' }
    if ($Kind -eq 'transcript' -and [Text.Encoding]::ASCII.GetString($Bytes,0,5) -eq '%PDF-') { throw 'A PDF is not a transcript text/Word source.' }
    if ($ContentType -and $ContentType -notmatch '^(text/(plain|vtt)|application/(octet-stream|pdf|zip|x-subrip|vnd\.openxmlformats-officedocument\.(wordprocessingml\.document|presentationml\.presentation)))$') { throw 'Unsupported asset content type.' }
    $isZip = $Bytes[0] -eq 80 -and $Bytes[1] -eq 75
    if ($isZip) {
        $memory = [IO.MemoryStream]::new($Bytes, $false)
        $zip = [IO.Compression.ZipArchive]::new($memory, [IO.Compression.ZipArchiveMode]::Read)
        try {
            if (-not $zip.GetEntry('[Content_Types].xml')) { throw 'ZIP is not an Office package.' }
            if ($Kind -eq 'deck') {
                if (-not $zip.GetEntry('ppt/presentation.xml')) { throw 'ZIP is not a PowerPoint deck.' }
                return @{extension='pptx'; bytes=$Bytes}
            }
            $document = $zip.GetEntry('word/document.xml')
            if (-not $document) { throw 'ZIP is not a Word transcript.' }
            if ($document.Length -gt 32MB) { throw 'Word XML exceeds the extraction limit.' }
            $reader = [IO.StreamReader]::new($document.Open())
            try { $xmlText = $reader.ReadToEnd() } finally { $reader.Dispose() }
            $settings = [Xml.XmlReaderSettings]::new()
            $settings.DtdProcessing = [Xml.DtdProcessing]::Prohibit
            $settings.XmlResolver = $null
            $xmlReader = [Xml.XmlReader]::Create([IO.StringReader]::new($xmlText), $settings)
            try {
                $xml = [Xml.XmlDocument]::new()
                $xml.XmlResolver = $null
                $xml.Load($xmlReader)
                $manager = [Xml.XmlNamespaceManager]::new($xml.NameTable)
                $manager.AddNamespace('w','http://schemas.openxmlformats.org/wordprocessingml/2006/main')
                $text = @($xml.SelectNodes('//w:p', $manager) | ForEach-Object { ($_.SelectNodes('.//w:t', $manager) | ForEach-Object InnerText) -join '' }) -join "`n"
            } finally { $xmlReader.Dispose() }
        } finally { $zip.Dispose(); $memory.Dispose() }
    } elseif ($Kind -eq 'deck') {
        if ([Text.Encoding]::ASCII.GetString($Bytes,0,5) -ne '%PDF-') { throw 'Deck is neither PDF nor PPTX.' }
        if ([Text.Encoding]::ASCII.GetString($Bytes) -notmatch '%%EOF') { throw 'Truncated PDF deck.' }
        return @{extension='pdf'; bytes=$Bytes}
    } else {
        $text = [Text.UTF8Encoding]::new($false,$true).GetString($Bytes).TrimStart([char]0xfeff)
        if ($text.Contains([char]0) -or $text -match '[\x01-\x08\x0e-\x1f]') { throw 'Transcript is not valid text.' }
    }
    if ($text.Trim().Length -lt 20) { throw 'Transcript contains insufficient text.' }
    return @{extension='txt'; text=$text}
}

function Get-SafeEventPath([string]$Root, [string]$Relative) {
    if ($Relative -notmatch '^[a-z0-9][a-z0-9./-]*$' -or $Relative -match '//|(^|/)\.{1,2}(/|$)') { throw 'Invalid event/session path.' }
    $path = Join-Path $Root ($Relative.Replace('/', [IO.Path]::DirectorySeparatorChar))
    Assert-NoLinkedAncestor $path
    return $path
}

function Invoke-InternalAcquisition {
    param([hashtable]$Roots, [hashtable]$Config, [hashtable]$Row, [scriptblock]$Request)
    $relative = "$($Config.output)/$($Row.path)"
    $session = Get-SafeEventPath $Roots.private $relative
    $assets = [Collections.Generic.List[object]]::new()
    $candidates = @($Row.transcripts | ForEach-Object { @{kind='transcript'; url=$_} }) + @($Row.decks | ForEach-Object { @{kind='deck'; url=$_} })
    $transcript = $null
    foreach ($mirror in @(@{path=$Roots.private}) + @($Roots.mirrors)) {
        foreach ($suffix in '_internal\transcript.txt', 'transcript.txt') {
            $existing = Join-Path (Get-SafeEventPath $mirror.path $relative) $suffix
            if (-not (Test-Path -LiteralPath $existing -PathType Leaf)) { continue }
            try {
                $content = Get-AssetContent ([IO.File]::ReadAllBytes($existing)) transcript 'text/plain'
                $transcript = @{kind='transcript'; status='reused'; file=$existing; hash=Get-ContentHash $content.text}
                break
            } catch { $assets.Add(@{kind='transcript'; status='failed'; reason='Existing transcript failed validation.'}) }
        }
        if ($transcript) { break }
    }
    if ($transcript) { $assets.Add($transcript) }
    foreach ($candidate in $candidates) {
        if ($candidate.kind -eq 'transcript' -and $transcript) { continue }
        $id = (Get-ContentHash (Get-PublicUrl $candidate.url)).Substring(0,12)
        $target = Join-Path $session $(if ($candidate.kind -eq 'transcript') {'_internal\transcript.txt'} else {"_internal\slides\$id"})
        $outcome = @{kind=$candidate.kind; id=$id; source=Get-PublicUrl $candidate.url; status='not-listed'}
        $temp = $null
        try {
            if (-not (Test-Path -LiteralPath $Roots.private)) { throw 'private-root-lost' }
            $existingDeck = @("$target.pdf","$target.pptx") | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
            if ($candidate.kind -eq 'deck' -and $existingDeck) {
                Get-AssetContent ([IO.File]::ReadAllBytes($existingDeck)) deck '' | Out-Null
                $outcome.status='reused'; $outcome.file=$existingDeck
            } elseif (-not $Config.assetsPermitted) {
                $outcome.status='restricted'; $outcome.reason='Asset permission has not been reviewed.'
            } else {
                $response = & $Request $candidate.url $Config $candidate.kind
                if (-not (Test-Path -LiteralPath $Roots.private)) { throw 'private-root-lost' }
                Assert-NoLinkedAncestor $session
                [IO.Directory]::CreateDirectory((Join-Path $session '_internal')) | Out-Null
                $temp = Join-Path $session ('_internal\acquire-' + [guid]::NewGuid().ToString('N') + '.tmp')
                [IO.File]::WriteAllBytes($temp, $response.bytes)
                $content = Get-AssetContent ([IO.File]::ReadAllBytes($temp)) $candidate.kind $response.contentType
                if ($candidate.kind -eq 'transcript') {
                    Write-AtomicText $target $content.text
                    $outcome.file=$target; $outcome.hash=Get-ContentHash $content.text
                    $transcript=$outcome
                } else {
                    $destination="$target.$($content.extension)"
                    [IO.Directory]::CreateDirectory((Split-Path $destination -Parent)) | Out-Null
                    [IO.File]::Move($temp,$destination,$true)
                    $outcome.file=$destination
                }
                $outcome.status='downloaded'
            }
        } catch {
            if ($_.Exception.Message -eq 'private-root-lost' -or -not (Test-Path -LiteralPath $Roots.private)) { throw 'Authorized private root was lost; ingestion stopped.' }
            $outcome.status = if ($_.Exception.Message -like 'restricted:*') {'restricted'} else {'failed'}
            # Exception messages may contain signed URLs; retain only a safe categorical reason.
            $outcome.reason = if ($outcome.status -eq 'restricted') {'Anonymous access or response type is restricted.'} else {'Asset request or content validation failed.'}
            Write-Warning "$($Row.code): $($candidate.kind) $($outcome.status)."
        } finally { if ($temp -and (Test-Path -LiteralPath $temp)) { Remove-Item -LiteralPath $temp -Force } }
        $assets.Add($outcome)
    }
    foreach ($kind in 'transcript','deck') {
        if (-not @($assets | Where-Object kind -eq $kind).Count) { $assets.Add(@{kind=$kind; status='not-listed'}) }
    }
    $Row.assets=$assets.ToArray()
    $Row.recapBasis=if ($transcript) {'transcript'} else {'session-page'}
}

function ConvertTo-MarkdownText([string]$Text) {
    return ($Text -replace '[\r\n]+',' ' -replace '([\\`*_{}\[\]<>#|])','\$1').Trim()
}

function Publish-EventRecaps {
    param([hashtable]$Roots, [hashtable]$Config, [hashtable]$Manifest, [hashtable]$Recaps, [array]$Selected, [scriptblock]$Checkpoint)
    foreach ($row in $Selected) {
        $row.publishEligible=$false
        if ($row.unresolved) { continue }
        $folder = Get-SafeEventPath $Roots.public "$($Config.output)/$($row.path)"
        $summary = Join-Path $folder 'summary.md'
        if ((Test-Path -LiteralPath $summary) -and -not $row.summaryOutputHash -and -not $row.pendingSummaryHash) {
            $Manifest.issues += @{identity=$row.identity; reason='unmatched-existing-page; not overwritten'}
            continue
        }
        if ((Test-Path -LiteralPath $summary) -and (Get-FileHash -LiteralPath $summary -Algorithm SHA256).Hash.ToLowerInvariant() -notin @($row.summaryOutputHash,$row.pendingSummaryHash)) {
            $Manifest.issues += @{identity=$row.identity; reason='author-edited-page; not overwritten'}
            continue
        }
        $recap = $Recaps[$row.identity]
        $sourceHash = if ($row.recapBasis -eq 'transcript') { ($row.assets | Where-Object { $_.kind -eq 'transcript' -and $_.status -in 'reused','downloaded' } | Select-Object -First 1).hash } else { $row.sourceHash }
        if (-not $recap -or $recap.sourceHash -ne $sourceHash -or $recap.basis -ne $row.recapBasis -or -not $recap.body) {
            throw "A reviewed $($row.recapBasis) recap with a matching evidence hash is required for $($row.code). Use the ingestion agent to prepare it internally."
        }
        if ($recap.body -match '(?i)Learn\.internal|[A-Z]:\\|/asset/Transcript/|sig=|token=|<script') { throw 'Recap contains private identifiers, asset links, or executable markup.' }
        if ($row.recapBasis -eq 'session-page' -and $recap.body -match '\b\d{1,2}:\d{2}(?::\d{2})?\b') { throw 'Page-only recaps must not invent timestamps.' }
        $title = ConvertTo-MarkdownText $row.title
        $heading = if ($row.code) { "$(ConvertTo-MarkdownText $row.code): $title" } else {$title}
        $speakers = @($row.speakers | ForEach-Object { '- ' + (ConvertTo-MarkdownText $_) }) -join "`n"
        $timing = ''
        if ($row.startUtc) {
            $zone = [TimeZoneInfo]::FindSystemTimeZoneById($Config.timeZone)
            $instant=if($row.startUtc -is [DateTime]){[DateTimeOffset]$row.startUtc}else{[DateTimeOffset]::Parse([string]$row.startUtc,[Globalization.CultureInfo]::InvariantCulture)}
            $date = [TimeZoneInfo]::ConvertTime($instant,$zone)
            $timing = "**Date:** $($date.ToString('yyyy-MM-dd HH:mm zzz')) ($($Config.timeZone))"
            if ($row.durationMinutes) { $timing += " · $($row.durationMinutes) minutes" }
            $timing += "`n`n"
        }
        $note = if ($row.recapBasis -eq 'transcript') {'This recap is based on a validated transcript. The full transcript is kept internally and is not redistributed here.'} else {'This recap is based on the official session page, including its description and organizer summary where available. Agenda-only evidence describes what the session was billed to cover, not what was delivered.'}
        $body = "# $heading`n`n${timing}**Organizer:** [$title]($($row.canonicalUrl))`n`n![$title - original session title card](images/001.01-session-title.png)`n`n---`n`n## 🎤 Speakers`n`n$speakers`n`n## 📋 Evidence basis`n`n$note`n`n## 💡 Session recap`n`n$($recap.body.Trim())`n`n## 🧭 Next steps`n`nReturn to the [event catalog](../../readme.md) or consult the organizer page for the original session.`n"
        if (Test-Path -LiteralPath $summary) {
            $frontmatter = [regex]::Match([IO.File]::ReadAllText($summary),'(?s)\A---\r?\n.*?\r?\n---\r?\n')
            if ($frontmatter.Success) { $body = $frontmatter.Value + "`n" + $body }
        } else {
            $body="---`ntitle: $($heading | ConvertTo-Json -Compress)`ndate: `"$([DateTime]::UtcNow.ToString('yyyy-MM-dd'))`"`ndescription: `"Evidence-based session recap with full known speaker credits and explicit source provenance.`"`n---`n`n"+$body
        }
        $expectedHash=Get-ContentHash $body
        if($row.summaryOutputHash -eq $expectedHash -and (Test-Path -LiteralPath $summary)){
            $row.publishEligible=$true
            continue
        }
        $row.pendingSummaryHash=$expectedHash
        if ($Checkpoint) { & $Checkpoint }
        Write-AtomicText $summary $body
        $row.recapHash=Get-ContentHash (ConvertTo-StableJson $recap)
        $row.summaryOutputHash=(Get-FileHash -LiteralPath $summary -Algorithm SHA256).Hash.ToLowerInvariant()
        [void]$row.Remove('pendingSummaryHash')
        $row.publishEligible=$true
        if ($Checkpoint) { & $Checkpoint }
    }
}

function Publish-EventIndex {
    param([hashtable]$Roots, [hashtable]$Config, [hashtable]$Manifest)
    $published = @($Manifest.sessions | Where-Object {
        $_.summaryOutputHash -and (Test-Path -LiteralPath (Join-Path (Get-SafeEventPath $Roots.public "$($Config.output)/$($_.path)") 'summary.md'))
    })
    $transcripts = @($published | Where-Object { @($_.assets | Where-Object { $_.kind -eq 'transcript' -and $_.status -in 'reused','downloaded' }).Count }).Count
    $decks = @($published | Where-Object { @($_.assets | Where-Object { $_.kind -eq 'deck' -and $_.status -in 'reused','downloaded' }).Count }).Count
    $coverage = @{published=$published.Count; transcriptRecaps=@($published | Where-Object recapBasis -eq 'transcript').Count; pageRecaps=@($published | Where-Object recapBasis -eq 'session-page').Count; validatedTranscripts=$transcripts; validatedDecks=$decks; completeness=$Manifest.completeness; issues=$Manifest.issues}
    $root = Get-SafeEventPath $Roots.public $Config.output
    $text = "# $($Config.title)`n`n$($Config.introduction)`n`n**Event dates:** $($Config.dates). **Source:** [Organizer catalog]($($Config.seed)).`n`n**Coverage:** $($coverage.published) local recaps; $($coverage.transcriptRecaps) transcript-backed, $($coverage.pageRecaps) session-page-based. Validated private holdings: $transcripts transcripts and $decks sessions with decks. Catalog scope: **$($Manifest.completeness)**.`n`n## 📋 Contents`n`n- [Featured](#featured)`n- [Categories](#categories)`n`n<a id=`"featured`"></a>`n## ⭐ Featured`n`n"
    foreach ($row in ($published | Sort-Object @{Expression={if($_.code -match '^KEY') {0} else {1}}},identity | Select-Object -First 10)) {
        $reason = if ($row.code -match '^KEY') {'Keynote: event-wide context.'} else {'Included in this evidence-validated catalog sample.'}
        $text += "- [$(ConvertTo-MarkdownText "$($row.code): $($row.title)")]($($row.path)/summary.md) — $reason [Organizer]($($row.canonicalUrl)).`n"
    }
    $text += "`n<a id=`"categories`"></a>`n## 🗂️ Categories`n"
    foreach ($category in $Config.categories) {
        $rows = @($published | Where-Object category -eq $category.path)
        if (-not $rows.Count) { continue }
        $text += "`n### $($category.label)`n`n"
        foreach ($row in $rows) {
            $text += "- [$(ConvertTo-MarkdownText "$($row.code): $($row.title)")]($($row.path)/summary.md) · $(ConvertTo-MarkdownText ($row.speakers -join ', ')). [Organizer]($($row.canonicalUrl)).`n"
        }
        $metadata = "label: $($category.label | ConvertTo-Json -Compress)`nicon: $($category.icon | ConvertTo-Json -Compress)`norder: $($category.order)`n"
        Write-AtomicText (Join-Path (Get-SafeEventPath $root $category.path) 'metadata.yml') $metadata
    }
    $text += "`n## 🧭 Conclusion`n`nOpen a local recap above for its evidence basis and speaker credits. This catalog reports only the coverage validated by this run; it doesn't imply every event session has been enumerated.`n"
    Write-AtomicText (Join-Path $root 'readme.md') $text
    Write-AtomicText (Join-Path (Get-SafeEventPath $Roots.private $Config.output) '_internal\coverage.json') (ConvertTo-StableJson $coverage)
    return $coverage
}
