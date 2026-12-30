#requires -Version 7.2
[CmdletBinding()]
param(
    [Parameter(Mandatory)][AllowEmptyCollection()][array]$Rows,
    [Parameter(Mandatory)][string]$PublicRoot,
    [Parameter(Mandatory)][string]$EventPath,
    [Parameter(Mandatory)][string]$StylePath
)
$ErrorActionPreference='Stop'
. (Join-Path $PSScriptRoot 'common.ps1')
if (-not $IsWindows) { throw 'The title-card renderer requires Windows System.Drawing; all other ingestion phases support PowerShell 7.' }
Add-Type -AssemblyName System.Drawing
$style=Get-Content -LiteralPath $StylePath -Raw -Encoding utf8 | ConvertFrom-Json -AsHashtable
if ($style.pattern -notin 'mosaic','orbits' -or -not $style.palette.Count -or -not $style.caption) { throw 'Invalid original title-card style profile.' }
function New-TextLayout($Graphics,[string]$Text,[string]$Family,[int]$MaxSize,[int]$MaxHeight) {
    if (-not $Text.Trim()) { return @{font=[Drawing.Font]::new($Family,12,[Drawing.GraphicsUnit]::Pixel);lines=@();lineHeight=0} }
    foreach($size in $MaxSize,40,36,32,28,24,20,16,12) {
        if($size -gt $MaxSize){continue}
        $font=[Drawing.Font]::new($Family,$size,[Drawing.FontStyle]::Regular,[Drawing.GraphicsUnit]::Pixel)
        $lines=[Collections.Generic.List[string]]::new()
        $line=''
        foreach($word in ($Text -split '\s+')) {
            $candidate=if($line){"$line $word"}else{$word}
            if($Graphics.MeasureString($candidate,$font).Width -le 720){$line=$candidate}
            else {
                if($line){$lines.Add($line)}
                $line=$word
                if($Graphics.MeasureString($word,$font).Width -gt 720){$lines.Clear();break}
            }
        }
        if($line){$lines.Add($line)}
        $height=[int][Math]::Ceiling($font.GetHeight($Graphics)*1.2)
        if($lines.Count -and $lines.Count*$height -le $MaxHeight -and @($lines | Where-Object {$Graphics.MeasureString($_,$font).Width -gt 720}).Count -eq 0){
            return @{font=$font;lines=$lines.ToArray();lineHeight=$height}
        }
        $font.Dispose()
    }
    throw 'Title/speaker text cannot fit the card without clipping; shorten the approved card text, preserving full credits on the page.'
}
$rendered=0
foreach($row in $Rows) {
    $inputHash=Get-ContentHash (ConvertTo-StableJson @{code=$row.code;title=$row.title;speakers=$row.speakers;style=$style})
    $folder=Get-SafeEventPath $PublicRoot "$EventPath/$($row.path)"
    $output=Join-Path $folder 'images\001.01-session-title.png'
    if($row.cardHash -eq $inputHash -and (Test-Path -LiteralPath $output) -and $row.cardOutputHash -eq (Get-FileHash -LiteralPath $output -Algorithm SHA256).Hash.ToLowerInvariant()){continue}
    $bitmap=[Drawing.Bitmap]::new(1280,720)
    $graphics=[Drawing.Graphics]::FromImage($bitmap)
    $disposables=[Collections.Generic.List[IDisposable]]::new()
    $disposables.Add($bitmap);$disposables.Add($graphics)
    $temp=$null
    try {
        $graphics.SmoothingMode=[Drawing.Drawing2D.SmoothingMode]::AntiAlias
        $graphics.TextRenderingHint=[Drawing.Text.TextRenderingHint]::AntiAliasGridFit
        $graphics.Clear([Drawing.ColorTranslator]::FromHtml($style.background))
        $random=[Random]::new([int]$style.seed)
        for($x=880;$x -lt 1280;$x+=48){
            for($y=0;$y -lt 720;$y+=48){
                if($random.NextDouble() -gt 0.42){continue}
                $color=[Drawing.ColorTranslator]::FromHtml($style.palette[$random.Next($style.palette.Count)])
                if($style.pattern -eq 'mosaic'){
                    $brush=[Drawing.SolidBrush]::new($color)
                    try{$graphics.FillRectangle($brush,$x,$y,42,42)}finally{$brush.Dispose()}
                }else{
                    $pen=[Drawing.Pen]::new($color,2)
                    try{$graphics.DrawEllipse($pen,$x,$y,72,72)}finally{$pen.Dispose()}
                }
            }
        }
        $title=New-TextLayout $graphics $row.title $style.titleFont 48 300
        $credits=New-TextLayout $graphics ($row.speakers -join ', ') $style.speakerFont 24 130
        $disposables.Add($title.font);$disposables.Add($credits.font)
        $foreground=[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml($style.foreground))
        $secondary=[Drawing.SolidBrush]::new([Drawing.ColorTranslator]::FromHtml($style.secondary))
        $badge=[Drawing.Font]::new($style.titleFont,26,[Drawing.GraphicsUnit]::Pixel)
        $caption=[Drawing.Font]::new($style.speakerFont,22,[Drawing.GraphicsUnit]::Pixel)
        foreach($item in $foreground,$secondary,$badge,$caption){$disposables.Add($item)}
        $graphics.DrawString([string]$row.code,$badge,$foreground,64,78)
        $y=180
        foreach($line in $title.lines){$graphics.DrawString($line,$title.font,$foreground,64,$y);$y+=$title.lineHeight}
        $y+=32
        foreach($line in $credits.lines){$graphics.DrawString($line,$credits.font,$secondary,64,$y);$y+=$credits.lineHeight}
        $graphics.DrawString($style.caption,$caption,$secondary,64,650)
        Assert-NoLinkedAncestor $output
        [IO.Directory]::CreateDirectory((Split-Path $output -Parent)) | Out-Null
        $temp="$output.$([guid]::NewGuid().ToString('N')).tmp"
        $bitmap.Save($temp,[Drawing.Imaging.ImageFormat]::Png)
        $sameOutput=(Test-Path -LiteralPath $output) -and (Get-FileHash -LiteralPath $temp -Algorithm SHA256).Hash -eq (Get-FileHash -LiteralPath $output -Algorithm SHA256).Hash
        if(-not $sameOutput){[IO.File]::Move($temp,$output,$true)}
        $row.cardHash=$inputHash
        $row.cardOutputHash=(Get-FileHash -LiteralPath $output -Algorithm SHA256).Hash.ToLowerInvariant()
        if(-not $sameOutput){$rendered++}
    }finally{
        foreach($item in $disposables){$item.Dispose()}
        if($temp -and (Test-Path -LiteralPath $temp)){Remove-Item -LiteralPath $temp -Force}
    }
}
Write-Output "Title-card batch: $rendered rendered; $($Rows.Count-$rendered) unchanged."
