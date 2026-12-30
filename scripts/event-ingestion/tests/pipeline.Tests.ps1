[CmdletBinding()]
param([string]$EvidenceRoot)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot '..\common.ps1')
. (Join-Path $PSScriptRoot '..\adapters\ignite.ps1')
. (Join-Path $PSScriptRoot '..\adapters\build.ps1')
function Assert-That([bool]$Condition,[string]$Message){if(-not $Condition){throw $Message}}
function Assert-Rejected([scriptblock]$Action){
    $failed=$false
    try{& $Action|Out-Null}catch{$failed=$true}
    Assert-That $failed 'An invalid input was accepted.'
}
function New-WordFixture([switch]$Deck){
    $memory=[IO.MemoryStream]::new()
    $zip=[IO.Compression.ZipArchive]::new($memory,[IO.Compression.ZipArchiveMode]::Create,$true)
    $entries=@{
        '[Content_Types].xml'='<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"/>'
        'word/document.xml'='<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:body><w:p><w:r><w:t>00:01:20 Synthetic transcript with useful timing and sufficient evidence.</w:t></w:r></w:p></w:body></w:document>'
    }
    if($Deck){$entries.Remove('word/document.xml');$entries['ppt/presentation.xml']='<p:presentation xmlns:p="http://schemas.openxmlformats.org/presentationml/2006/main"/>'}
    foreach($entry in $entries.GetEnumerator()){
        $writer=[IO.StreamWriter]::new($zip.CreateEntry($entry.Key).Open())
        try{$writer.Write($entry.Value)}finally{$writer.Dispose()}
    }
    $zip.Dispose()
    try{return ,$memory.ToArray()}finally{$memory.Dispose()}
}
$temp=Join-Path ([IO.Path]::GetTempPath()) ('ingestion-pipeline-'+[guid]::NewGuid().ToString('N'))
try{
    $public=Join-Path $temp 'public'
    $private=Join-Path $temp 'private'
    foreach($root in $public,$private){New-Item -ItemType Directory -Path $root -Force|Out-Null}
    $roots=@{public=$public;private=$private;mirrors=@()}
    $config=@{
        id='fixture-event';output='02.00-events/202611-fixture';seed='https://ignite.microsoft.com/en-US/sessions/opaque-detail'
        title='Synthetic event';introduction='Synthetic event fixture, not conference material.';dates='November 2026';locale='en-US'
        timeZone='UTC';detailOnly=$true;allowedHosts=@('ignite.microsoft.com','medius.microsoft.com');accessReviewed=$true;assetsPermitted=$true
        categories=@(@{path='01-sessions';label='Sessions';icon='bi-mic';order=1;match='.';codeMatch='.'})
    }
    $script:requests=[Collections.Generic.List[string]]::new()
    $script:vtt=[Text.Encoding]::UTF8.GetBytes("WEBVTT`n`n00:00:01.000 --> 00:00:05.000`nSynthetic transcript: the fixture discusses robust evidence handling.`n")
    $script:pdf=[Text.Encoding]::ASCII.GetBytes("%PDF-1.4`n1 0 obj << /Type /Catalog >> endobj`n%%EOF`n")
    $script:html='<script id="vike_pageContext" type="application/json">'+(@{
        dehydratedReactQueryState=@{queries=@(@{state=@{data=@{
            sessionId='opaque';sessionInstanceId='opaque-detail';sessionCode='KEY01';title='An evidence-based keynote'
            description='<p>This keynote is billed to cover reliable event acquisition and careful handling of public session evidence.</p>'
            speakerNames='Speaker One, Speaker Two';captionFileLink='https://medius.microsoft.com/video/asset/Transcript/fixture.docx'
            slideDeck=@('https://ignite.microsoft.com/deck-one.pdf','https://ignite.microsoft.com/deck-two.pdf','https://ignite.microsoft.com/login-deck.pdf')
            downloadVideoLink='https://medius.microsoft.com/video/asset/HIGHMP4/never';onDemandThumbnail='https://medius.microsoft.com/video/asset/Thumbnail/never'
            sessionType=@{displayValue='Keynote'};startDateTime='2026-11-17T18:00:00Z';durationInMinutes=120
        }}})}
    }|ConvertTo-Json -Depth 20 -Compress)+'</script>'
    $request={
        param($Url,$Config,$Kind)
        $script:requests.Add($Url)
        if($Kind -eq 'page'){return @{bytes=[Text.Encoding]::UTF8.GetBytes($script:html);contentType='text/html'}}
        if($Url -match 'login-deck'){return @{bytes=[Text.Encoding]::UTF8.GetBytes('<html><form>Sign in</form></html>');contentType='text/html'}}
        if($Kind -eq 'transcript'){return @{bytes=$script:vtt;contentType='application/vnd.openxmlformats-officedocument.wordprocessingml.document'}}
        return @{bytes=$script:pdf;contentType='application/pdf'}
    }
    $discovery=Invoke-IgniteDiscovery $config $request
    Assert-That ($discovery.rows.Count -eq 1 -and $discovery.completeness -eq 'partial') 'Detail discovery claimed completeness or lost its row.'
    Assert-That ($discovery.rows[0].canonicalUrl -eq $config.seed) 'Opaque source URL was replaced with the display code.'
    $pageRequest={
        param($Url,$Config,$Kind)
        if($Url -match '/sessions/$'){
            $body='<title>Synthetic catalog</title><meta name="description" content="This synthetic catalog lists upcoming sessions and is not itself a session recap."><a href="/en-US/sessions/html-only">Session</a>'
        }else{
            $body='<h1>An HTML-only session</h1><meta content="This session is billed to explain careful source validation and reliable publication without unsupported claims." name="description">'
        }
        return @{bytes=[Text.Encoding]::UTF8.GetBytes($body);contentType='text/html'}
    }
    foreach($adapter in 'Build','Ignite'){
        $catalogConfig=$config.Clone()
        $catalogConfig.seed="https://$($adapter.ToLowerInvariant()).microsoft.com/en-US/sessions/"
        $catalogConfig.detailOnly=$false
        $fallbackDiscovery=& "Invoke-${adapter}Discovery" $catalogConfig $pageRequest
        Assert-That ($fallbackDiscovery.rows.Count -eq 1) "$adapter lost HTML-only detail evidence or published a catalog as a session."
        Assert-That ($fallbackDiscovery.rows[0].canonicalUrl -eq "$($catalogConfig.seed)html-only") "$adapter assigned detail evidence to the wrong source."
        $emptyRequest={param($Url,$Config,$Kind) @{bytes=[Text.Encoding]::UTF8.GetBytes('<h1>Title only</h1>');contentType='text/html'}}
        $emptyDiscovery=& "Invoke-${adapter}Discovery" $config $emptyRequest
        Assert-That ($emptyDiscovery.rows.Count -eq 0 -and $emptyDiscovery.issues[0].reason -eq 'detail-without-usable-page-evidence') "$adapter did not report an empty detail source."
        $gatedRequest={param($Url,$Config,$Kind) throw 'restricted: synthetic gated source'}
        $gatedDiscovery=& "Invoke-${adapter}Discovery" $config $gatedRequest
        Assert-That ($gatedDiscovery.rows.Count -eq 0 -and $gatedDiscovery.issues[0].reason -eq 'source-unavailable-or-gated') "$adapter reused stale HTML after a gated fetch."
    }
    $manifest=New-EventManifest $config $discovery.rows $null 'partial'
    $row=$manifest.sessions[0]
    Invoke-InternalAcquisition $roots $config $row $request
    Assert-That ($row.recapBasis -eq 'transcript') 'Disguised VTT did not produce a transcript.'
    Assert-That (@($row.assets|Where-Object { $_.kind -eq 'deck' -and $_.status -eq 'downloaded' }).Count -eq 2) 'Two validated decks were not acquired internally.'
    Assert-That (@($row.assets|Where-Object status -eq 'restricted').Count -eq 1) 'Login response was not restricted.'
    Assert-That (@($script:requests|Where-Object {$_ -match 'HIGHMP4|Thumbnail|Embed|player'}).Count -eq 0) 'Prohibited media was requested.'
    $word=Get-AssetContent (New-WordFixture) transcript 'application/octet-stream'
    Assert-That ($word.text -match '00:01:20 Synthetic') 'Word normalization lost timing/text.'
    $deck=Get-AssetContent (New-WordFixture -Deck) deck 'application/octet-stream'
    Assert-That ($deck.extension -eq 'pptx') 'PowerPoint package was not recognized.'
    Assert-Rejected {Get-AssetContent (New-WordFixture -Deck) transcript 'application/octet-stream'}
    Assert-Rejected {Get-AssetContent $script:pdf transcript 'application/pdf'}
    Assert-Rejected {Invoke-EventRequest 'https://medius.microsoft.com/video/asset/HIGHMP4/never' $config page}
    $firstRequests=$script:requests.Count
    Invoke-InternalAcquisition $roots $config $row $request
    Assert-That (@($row.assets|Where-Object { $_.status -eq 'reused' }).Count -eq 3) 'Valid same-session assets were not reused.'
    Assert-That ($script:requests.Count -eq $firstRequests+1) 'Unchanged valid assets were downloaded again.'

    $additional=@()
    foreach($id in 'repeat-one','repeat-two','page-only','title-only'){
        $additional+=@{
            occurrenceId=$id;code=$(if($id -like 'repeat-*'){'BRK206'}else{$id});title=$(if($id -like 'repeat-*'){'Same display code and title'}else{$id})
            canonicalUrl="https://ignite.microsoft.com/en-US/sessions/$id";speakers=@('Speaker One','Speaker Two','Speaker Three','Speaker Four','Speaker Five')
            description=$(if($id -eq 'title-only'){''}else{'The organizer bills this session as an introduction to robust evidence handling and repeat occurrence identity.'})
            organizerSummary='';track='Session';transcripts=@();decks=@()
        }
    }
    $allRows=@($discovery.rows)+@($discovery.rows)+$additional
    $manifest=New-EventManifest $config $allRows $manifest 'partial'
    Assert-That ($manifest.sessions.Count -eq 4) 'Duplicate/thin-evidence filtering or distinct repeats failed.'
    Assert-That (@($manifest.sessions|Select-Object -ExpandProperty path -Unique).Count -eq 4) 'Slug collision was not disambiguated.'
    Assert-That (@($manifest.issues|Where-Object reason -eq 'insufficient-page-evidence').Count -eq 1) 'Thin evidence was not reported.'
    $original=$discovery.rows[0]|ConvertTo-Json -Depth 30|ConvertFrom-Json -AsHashtable
    $conflicting=$discovery.rows[0]|ConvertTo-Json -Depth 30|ConvertFrom-Json -AsHashtable
    $conflicting.description='This conflicting session record describes entirely different content and should be held for review.'
    $conflictManifest=New-EventManifest $config @($original,$conflicting) $null 'partial'
    Assert-That ($conflictManifest.sessions[0].unresolved -and $conflictManifest.issues[0].reason -eq 'conflicting-source-evidence') 'Conflicting source identity was not held for review.'
    $pageRow=$manifest.sessions|Where-Object identity -like '*page-only'|Select-Object -First 1
    $pageRow.title='A deliberately long synthetic session title about reliable event acquisition, careful source validation, repeat occurrence identities, restartable publication, full speaker attribution, and original title artwork without clipping or unsupported claims'
    $recaps=@{}
    foreach($session in $manifest.sessions){
        if($session.identity -ne $row.identity){Invoke-InternalAcquisition $roots $config $session $request}
        $sourceHash=if($session.recapBasis -eq 'transcript'){($session.assets|Where-Object kind -eq 'transcript'|Select-Object -First 1).hash}else{$session.sourceHash}
        $recaps[$session.identity]=@{basis=$session.recapBasis;sourceHash=$sourceHash;body='The organizer billed this session as an introduction to reliable evidence handling. Its agenda emphasizes careful source validation rather than unsupported claims about delivered demonstrations.'}
    }
    $selected=@($manifest.sessions[0])
    Publish-EventRecaps $roots $config $manifest $recaps $selected
    Publish-EventRecaps $roots $config $manifest $recaps $manifest.sessions
    $coverage=Publish-EventIndex $roots $config $manifest
    Assert-That ($coverage.published -eq 4 -and $coverage.transcriptRecaps+$coverage.pageRecaps -eq 4) 'Coverage does not reconcile to published recaps.'
    $style=Join-Path $PSScriptRoot '..\events\ignite-2026\event-style.json'
    $renderer=Join-Path $PSScriptRoot '..\render-title-cards.ps1'
    $batch=@(& $renderer -Rows $manifest.sessions -PublicRoot $public -EventPath $config.output -StylePath $style)
    Assert-That (($batch -join '') -match '4 rendered') 'The single batch did not render one card per recap.'
    foreach($session in $manifest.sessions){
        $folder=Get-SafeEventPath $public "$($config.output)/$($session.path)"
        $image=[Drawing.Image]::FromFile((Join-Path $folder 'images\001.01-session-title.png'))
        try{Assert-That ($image.Width -eq 1280 -and $image.Height -eq 720) 'Wrong card dimensions.'}finally{$image.Dispose()}
        $summary=Get-Content (Join-Path $folder 'summary.md') -Raw
        Assert-That ($summary -match '\.png\)\r?\n\r?\n---') 'Image is adjacent to a setext rule.'
        if($session.recapBasis -eq 'session-page'){Assert-That ($summary -match 'official session page' -and $summary -notmatch '\b\d{1,2}:\d{2}\b') 'Page recap basis or timestamps are incorrect.'}
        foreach($speaker in $session.speakers){Assert-That ($summary.Contains($speaker)) 'A known speaker is missing from the page.'}
        if($EvidenceRoot -and $session.identity -like '*page-only'){
            [IO.Directory]::CreateDirectory($EvidenceRoot)|Out-Null
            Copy-Item -LiteralPath (Join-Path $folder 'images\001.01-session-title.png') -Destination (Join-Path $EvidenceRoot 'long-title-many-speakers.png')
        }
    }
    $before=@{}
    foreach($file in Get-ChildItem $public -Recurse -File){$before[$file.FullName]=@{hash=(Get-FileHash $file.FullName).Hash;time=$file.LastWriteTimeUtc.Ticks}}
    Publish-EventRecaps $roots $config $manifest $recaps $manifest.sessions
    & $renderer -Rows $manifest.sessions -PublicRoot $public -EventPath $config.output -StylePath $style|Out-Null
    Publish-EventIndex $roots $config $manifest|Out-Null
    foreach($file in Get-ChildItem $public -Recurse -File){
        Assert-That ($before[$file.FullName].hash -eq (Get-FileHash $file.FullName).Hash -and $before[$file.FullName].time -eq $file.LastWriteTimeUtc.Ticks) 'Unchanged rerun modified public output.'
        Assert-That ($file.Name -in 'summary.md','readme.md','metadata.yml','001.01-session-title.png') 'Disallowed public asset/file.'
    }
    $manifest.sessions[0].title='A changed original title'
    $batch=@(& $renderer -Rows $manifest.sessions -PublicRoot $public -EventPath $config.output -StylePath $style)
    Assert-That (($batch -join '') -match '1 rendered') 'One changed title invalidated unrelated cards.'
    $page=$manifest.sessions|Where-Object recapBasis -eq 'session-page'|Select-Object -First 1
    $recaps[$page.identity].body='Fabricated demonstration at 00:32:10.'
    Assert-Rejected {Publish-EventRecaps $roots $config $manifest $recaps @($page)}
    Write-Output 'PASS: embedded discovery, opaque URLs, private VTT/Word/decks, restricted HTML, zero media requests, thin evidence, repeat identities, interruption/resume, unchanged outputs, 1280x720 cards, and one-title invalidation.'
}finally{
    if(Test-Path -LiteralPath $temp){Remove-Item -LiteralPath $temp -Recurse -Force}
}
