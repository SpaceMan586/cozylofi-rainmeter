# Single-instance mutex so refreshing Rainmeter never spawns duplicates
$createdNew = $false
$mutex = New-Object System.Threading.Mutex($true, "Local\CozyLofiMediaWatcherMutex", [ref]$createdNew)
if (-not $createdNew) { exit 0 }

Add-Type -AssemblyName System.Runtime.WindowsRuntime
Add-Type -AssemblyName System.Drawing

$asTaskGeneric = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
    $_.Name -eq 'AsTask' -and $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
})[0]

$asStreamForRead = ([System.IO.WindowsRuntimeStreamExtensions].GetMethods() | Where-Object {
    $_.Name -eq 'AsStreamForRead' -and $_.GetParameters().Count -eq 1
})[0]

function Await($WinRtTask, $ResultType) {
    $asTask = $asTaskGeneric.MakeGenericMethod($ResultType)
    $netTask = $asTask.Invoke($null, @($WinRtTask))
    $netTask.Wait(-1) | Out-Null
    $netTask.Result
}

function Format-Source($raw) {
    if (-not $raw) { return "MEDIA" }
    $r = $raw.ToLower()
    if ($r -match "spotify") { return "SPOTIFY" }
    if ($r -match "opera") { return "OPERA GX" }
    if ($r -match "chrome") { return "CHROME" }
    if ($r -match "msedge|edge") { return "EDGE" }
    if ($r -match "firefox") { return "FIREFOX" }
    if ($r -match "brave") { return "BRAVE" }
    if ($r -match "vlc") { return "VLC" }
    if ($r -match "apple|itunes") { return "APPLE" }
    if ($r -match "discord") { return "DISCORD" }
    if ($r -match "music|zunemusic|mediaplayer") { return "PLAYER" }
    $clean = ($raw -replace '\.exe$', '' -split '[\\!._]')[-1]
    if ($clean.Length -gt 10) { $clean = $clean.Substring(0, 10) }
    return $clean.ToUpper()
}

function Sanitize-Text($t, $fallback) {
    if ([string]::IsNullOrWhiteSpace($t)) { return $fallback }
    return ($t -replace '[\r\n]+', ' ').Trim()
}

function Save-SquareThumbnail($thumbRef, $outPath) {
    if (-not $thumbRef) { return $false }
    try {
        $stream = Await ($thumbRef.OpenReadAsync()) ([Windows.Storage.Streams.IRandomAccessStreamWithContentType])
        $netStream = $asStreamForRead.Invoke($null, @($stream))
        $img = [System.Drawing.Image]::FromStream($netStream)
        $side = [Math]::Min($img.Width, $img.Height)
        $srcX = [int](($img.Width - $side) / 2)
        $srcY = [int](($img.Height - $side) / 2)
        $bmp = New-Object System.Drawing.Bitmap(96, 96)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $dstRect = New-Object System.Drawing.Rectangle(0, 0, 96, 96)
        $srcRect = New-Object System.Drawing.Rectangle($srcX, $srcY, $side, $side)
        $g.DrawImage($img, $dstRect, $srcRect, [System.Drawing.GraphicsUnit]::Pixel)
        $bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
        $g.Dispose(); $bmp.Dispose(); $img.Dispose(); $netStream.Dispose()
        return $true
    } catch {
        return $false
    }
}

[Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager,Windows.Media.Control,ContentType=WindowsRuntime] | Out-Null
[Windows.Storage.Streams.IRandomAccessStreamWithContentType,Windows.Storage.Streams,ContentType=WindowsRuntime] | Out-Null

$mgr = Await ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager]::RequestAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionManager])

$rm = "C:\Program Files\Rainmeter\Rainmeter.exe"
$cfg = "CozyLofi\NowPlaying"
$stateFile = Join-Path $PSScriptRoot "MediaState.inc"
$lastKey = ""
$lastTrackKey = ""
$coverToggle = $false
$currentCoverName = ""

try {
    while ($true) {
        if (-not (Get-Process Rainmeter -ErrorAction SilentlyContinue)) { break }

        $title = "No media playing"
        $artist = "Waiting for audio signal..."
        $source = "IDLE"
        $status = "IDLE"
        $ledColor = "42,66,94,255"
        $statusColor = "92,124,158,220"
        $playBtn = ">"
        $hasCover = 0
        $coverPath = ""

        try {
            $session = $mgr.GetCurrentSession()
            if ($session) {
                $info = Await ($session.TryGetMediaPropertiesAsync()) ([Windows.Media.Control.GlobalSystemMediaTransportControlsSessionMediaProperties])
                $pb = $session.GetPlaybackInfo()
                $pbState = "$($pb.PlaybackStatus)"

                if ($info -and (-not [string]::IsNullOrWhiteSpace($info.Title))) {
                    $title = Sanitize-Text $info.Title "Unknown Track"
                    $artist = Sanitize-Text $info.Artist "Unknown Artist"
                    $source = Format-Source $session.SourceAppUserModelId
                    if ($pbState -eq "Playing") {
                        $status = "PLAYING"
                        $ledColor = "158,240,84,255"
                        $statusColor = "158,240,84,255"
                        $playBtn = "||"
                    } elseif ($pbState -eq "Paused") {
                        $status = "PAUSED"
                        $ledColor = "245,220,107,255"
                        $statusColor = "245,220,107,255"
                        $playBtn = ">"
                    } else {
                        $status = "STOPPED"
                        $ledColor = "255,59,141,255"
                        $statusColor = "255,59,141,255"
                        $playBtn = ">"
                    }

                    $trackKey = "$title|$artist|$source"
                    if ($trackKey -ne $lastTrackKey) {
                        $lastTrackKey = $trackKey
                        $coverToggle = -not $coverToggle
                        $nextName = if ($coverToggle) { "cover_a.png" } else { "cover_b.png" }
                        $outFile = Join-Path $PSScriptRoot $nextName
                        if (Save-SquareThumbnail $info.Thumbnail $outFile) {
                            $currentCoverName = $nextName
                        } else {
                            $currentCoverName = ""
                        }
                    }

                    if ($currentCoverName) {
                        $hasCover = 1
                        $coverPath = "#@#$currentCoverName"
                    }
                } else {
                    $lastTrackKey = ""
                    $currentCoverName = ""
                }
            } else {
                $lastTrackKey = ""
                $currentCoverName = ""
            }
        } catch {
            # Ignore transient WinRT session errors
        }

        $key = "$title|$artist|$source|$status|$coverPath"
        if ($key -ne $lastKey) {
            $lastKey = $key
            $coverHidden = if ($hasCover -eq 1) { 0 } else { 1 }
            $placeholderHidden = if ($hasCover -eq 1) { 1 } else { 0 }
            $inc = @(
                "[Variables]"
                "TrackTitle=$title"
                "TrackArtist=$artist"
                "TrackSource=[$source]"
                "TrackStatus=$status"
                "TrackStatusColor=$statusColor"
                "TrackLedColor=$ledColor"
                "TrackPlayBtn=$playBtn"
                "TrackCover=$coverPath"
                "CoverHidden=$coverHidden"
                "PlaceholderHidden=$placeholderHidden"
            ) -join "`r`n"
            [System.IO.File]::WriteAllText($stateFile, $inc, [System.Text.Encoding]::Unicode)
            & $rm "!Refresh" $cfg
        }

        Start-Sleep -Milliseconds 1200
    }
} finally {
    $mutex.ReleaseMutex() | Out-Null
    $mutex.Dispose()
}
