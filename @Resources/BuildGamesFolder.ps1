Add-Type -AssemblyName System.Drawing

$gamesDir = "C:\Users\SpaceMan586\Desktop\Games"
$iconDir  = "C:\Users\SpaceMan586\Documents\Rainmeter\Skins\CozyLofi\@Resources\GameIcons"
$skinDir  = "C:\Users\SpaceMan586\Documents\Rainmeter\Skins\CozyLofi\GamesFolder"
$skinFile = Join-Path $skinDir "GamesFolder.ini"

if (-not (Test-Path $iconDir)) { New-Item -ItemType Directory -Path $iconDir | Out-Null }
if (-not (Test-Path $skinDir)) { New-Item -ItemType Directory -Path $skinDir | Out-Null }

Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;
public class IconHelper {
    [DllImport("shell32.dll", CharSet = CharSet.Auto)]
    public static extern uint ExtractIconEx(string lpszFile, int nIconIndex, IntPtr[] phiconLarge, IntPtr[] phiconSmall, uint nIcons);
    [DllImport("user32.dll")]
    public static extern bool DestroyIcon(IntPtr hIcon);
}
"@

$wsh = New-Object -ComObject WScript.Shell

function Save-FallbackIcon($outPng, $label) {
    $bmp = New-Object System.Drawing.Bitmap(44, 44)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.Clear([System.Drawing.Color]::Transparent)
    $bg = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(140, 18, 42, 48))
    $pen = New-Object System.Drawing.Pen([System.Drawing.Color]::FromArgb(180, 77, 230, 242), 1.5)
    $g.FillRectangle($bg, 3, 3, 38, 38)
    $g.DrawRectangle($pen, 3, 3, 38, 38)
    $abbr = (($label -replace '[^A-Za-z0-9 ]', '') -split '\s+' | Where-Object { $_ } | ForEach-Object { $_[0] }) -join ''
    if ($abbr.Length -gt 2) { $abbr = $abbr.Substring(0, 2) }
    if (-not $abbr) { $abbr = "GG" }
    $font = New-Object System.Drawing.Font("Cascadia Mono", 11, [System.Drawing.FontStyle]::Bold)
    $br = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 77, 230, 242))
    $sf = New-Object System.Drawing.StringFormat
    $sf.Alignment = [System.Drawing.StringAlignment]::Center
    $sf.LineAlignment = [System.Drawing.StringAlignment]::Center
    $g.DrawString($abbr.ToUpper(), $font, $br, (New-Object System.Drawing.RectangleF(3, 3, 38, 38)), $sf)
    $bmp.Save($outPng, [System.Drawing.Imaging.ImageFormat]::Png)
    $sf.Dispose(); $br.Dispose(); $font.Dispose(); $pen.Dispose(); $bg.Dispose(); $g.Dispose(); $bmp.Dispose()
}

function Save-IconFromSource($srcFile, $idx, $outPng) {
    if (-not $srcFile) { return $false }
    $srcFile = [Environment]::ExpandEnvironmentVariables($srcFile.Trim().Trim('"'))
    if (-not (Test-Path $srcFile)) { return $false }
    try {
        $ico = $null
        if ($srcFile -match '\.ico$') {
            $ico = New-Object System.Drawing.Icon($srcFile, 48, 48)
        } else {
            $large = New-Object IntPtr[] 1
            $small = New-Object IntPtr[] 1
            $cnt = [IconHelper]::ExtractIconEx($srcFile, $idx, $large, $small, 1)
            if ($cnt -gt 0 -and $large[0] -ne [IntPtr]::Zero) {
                $ico = [System.Drawing.Icon]::FromHandle($large[0]).Clone()
                [IconHelper]::DestroyIcon($large[0]) | Out-Null
                if ($small[0] -ne [IntPtr]::Zero) { [IconHelper]::DestroyIcon($small[0]) | Out-Null }
            } else {
                $ico = [System.Drawing.Icon]::ExtractAssociatedIcon($srcFile)
            }
        }
        if (-not $ico) { return $false }
        $srcBmp = $ico.ToBitmap()
        $bmp = New-Object System.Drawing.Bitmap(44, 44)
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
        $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $g.Clear([System.Drawing.Color]::Transparent)
        $g.DrawImage($srcBmp, 2, 2, 40, 40)
        $bmp.Save($outPng, [System.Drawing.Imaging.ImageFormat]::Png)
        $g.Dispose(); $bmp.Dispose(); $srcBmp.Dispose(); $ico.Dispose()
        return $true
    } catch {
        return $false
    }
}

$items = Get-ChildItem $gamesDir -File | Where-Object { $_.Extension -in '.lnk', '.url' } | Sort-Object Name

$cols = 8
$cellW = 86
$cellH = 74
$padX = 16
$headerH = 40
$padBottom = 14
$rows = [Math]::Ceiling($items.Count / $cols)
$totalW = ($cols * $cellW) + ($padX * 2)
$totalH = $headerH + ($rows * $cellH) + $padBottom

$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("[Rainmeter]")
[void]$sb.AppendLine("Update=1000")
[void]$sb.AppendLine("AccurateText=1")
[void]$sb.AppendLine("DynamicWindowSize=1")
[void]$sb.AppendLine("BackgroundMode=1")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("[Metadata]")
[void]$sb.AppendLine("Name=CozyLofi Games App Folder")
[void]$sb.AppendLine("Author=Antigravity")
[void]$sb.AppendLine("Information=Phone-style frosted glass app folder popup for Desktop\Games")
[void]$sb.AppendLine("Version=1.0")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("@Include=#@#Variables.inc")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("[PanelBg]")
[void]$sb.AppendLine("Meter=Shape")
[void]$sb.AppendLine("Shape=Rectangle 2,2,$($totalW - 4),$($totalH - 4),18 | Fill Color 10,26,30,224 | StrokeWidth 1.4 | Stroke Color #GlassBorder#")
[void]$sb.AppendLine("Shape2=Rectangle 3,3,$($totalW - 6),34,17 | Fill Color #GlassHighlight# | StrokeWidth 0")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("[HeaderTitle]")
[void]$sb.AppendLine("Meter=String")
[void]$sb.AppendLine("X=18")
[void]$sb.AppendLine("Y=12")
[void]$sb.AppendLine("FontFace=#FontMono#")
[void]$sb.AppendLine("FontSize=9")
[void]$sb.AppendLine("FontWeight=700")
[void]$sb.AppendLine("FontColor=#Yellow#")
[void]$sb.AppendLine("AntiAlias=1")
[void]$sb.AppendLine("Text=// GAMES ($($items.Count))")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("[BtnOpenDir]")
[void]$sb.AppendLine("Meter=String")
[void]$sb.AppendLine("X=$($totalW - 44)")
[void]$sb.AppendLine("Y=12")
[void]$sb.AppendLine("StringAlign=RightTop")
[void]$sb.AppendLine("FontFace=#FontMono#")
[void]$sb.AppendLine("FontSize=8")
[void]$sb.AppendLine("FontColor=#Cyan#")
[void]$sb.AppendLine("AntiAlias=1")
[void]$sb.AppendLine("Text=[OPEN FOLDER]")
[void]$sb.AppendLine("LeftMouseUpAction=[`"C:\Users\SpaceMan586\Desktop\Games`"][!DeactivateConfig `"CozyLofi\GamesFolder`"]")
[void]$sb.AppendLine("")
[void]$sb.AppendLine("[BtnClose]")
[void]$sb.AppendLine("Meter=String")
[void]$sb.AppendLine("X=$($totalW - 18)")
[void]$sb.AppendLine("Y=10")
[void]$sb.AppendLine("StringAlign=RightTop")
[void]$sb.AppendLine("FontFace=#FontMono#")
[void]$sb.AppendLine("FontSize=10")
[void]$sb.AppendLine("FontWeight=700")
[void]$sb.AppendLine("FontColor=#Pink#")
[void]$sb.AppendLine("AntiAlias=1")
[void]$sb.AppendLine("Text=X")
[void]$sb.AppendLine("LeftMouseUpAction=[!DeactivateConfig `"CozyLofi\GamesFolder`"]")
[void]$sb.AppendLine("ToolTipText=Close Folder")
[void]$sb.AppendLine("")

$i = 0
foreach ($item in $items) {
    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($item.Name)
    $displayName = ($baseName -replace '_', ' ').Trim()
    $iconName = "game_$i.png"
    $outPng = Join-Path $iconDir $iconName

    $saved = $false
    if ($item.Extension -eq '.url') {
        $lines = Get-Content $item.FullName -ErrorAction SilentlyContinue
        $iconFile = ($lines | Where-Object { $_ -match '^IconFile=' } | Select-Object -First 1) -replace '^IconFile=', ''
        $iconIdxRaw = ($lines | Where-Object { $_ -match '^IconIndex=' } | Select-Object -First 1) -replace '^IconIndex=', ''
        $iconIdx = if ($iconIdxRaw -match '^\d+$') { [int]$iconIdxRaw } else { 0 }
        $saved = Save-IconFromSource $iconFile $iconIdx $outPng
    } elseif ($item.Extension -eq '.lnk') {
        try {
            $sc = $wsh.CreateShortcut($item.FullName)
            $il = $sc.IconLocation
            $src = ""
            $idx = 0
            if ($il -and ($il -notmatch '^,\s*0$')) {
                $parts = $il -split ','
                $src = $parts[0]
                if ($parts.Count -gt 1 -and $parts[1] -match '^-?\d+$') { $idx = [int]$parts[1] }
            }
            if (-not $src -or -not (Test-Path ([Environment]::ExpandEnvironmentVariables($src.Trim('"'))))) {
                $src = $sc.TargetPath
                $idx = 0
            }
            $saved = Save-IconFromSource $src $idx $outPng
        } catch {}
    }

    if (-not $saved) { Save-FallbackIcon $outPng $displayName }

    $col = $i % $cols
    $row = [Math]::Floor($i / $cols)
    $x = $padX + ($col * $cellW)
    $y = $headerH + ($row * $cellH)
    $cx = $x + [int]($cellW / 2)

    $safePath = $item.FullName
    $safeTip = $displayName -replace '[\r\n]+', ' '

    [void]$sb.AppendLine("[TileBg$i]")
    [void]$sb.AppendLine("Meter=Shape")
    [void]$sb.AppendLine("X=$($x + 4)")
    [void]$sb.AppendLine("Y=$($y + 2)")
    [void]$sb.AppendLine("Shape=Rectangle 0,0,$($cellW - 8),$($cellH - 6),10 | Fill Color 0,0,0,1 | StrokeWidth 0")
    [void]$sb.AppendLine("MouseOverAction=[!SetOption TileBg$i Shape `"Rectangle 0,0,$($cellW - 8),$($cellH - 6),10 | Fill Color 77,230,242,32 | StrokeWidth 1 | Stroke Color #Cyan#`"][!UpdateMeter *][!Redraw]")
    [void]$sb.AppendLine("MouseLeaveAction=[!SetOption TileBg$i Shape `"Rectangle 0,0,$($cellW - 8),$($cellH - 6),10 | Fill Color 0,0,0,1 | StrokeWidth 0`"][!UpdateMeter *][!Redraw]")
    [void]$sb.AppendLine("LeftMouseUpAction=[`"$safePath`"][!DeactivateConfig `"CozyLofi\GamesFolder`"]")
    [void]$sb.AppendLine("ToolTipText=$safeTip")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("[TileIcon$i]")
    [void]$sb.AppendLine("Meter=Image")
    [void]$sb.AppendLine("ImageName=#@#GameIcons\$iconName")
    [void]$sb.AppendLine("X=$($cx - 20)")
    [void]$sb.AppendLine("Y=$($y + 8)")
    [void]$sb.AppendLine("W=40")
    [void]$sb.AppendLine("H=40")
    [void]$sb.AppendLine("")
    [void]$sb.AppendLine("[TileLbl$i]")
    [void]$sb.AppendLine("Meter=String")
    [void]$sb.AppendLine("X=$cx")
    [void]$sb.AppendLine("Y=$($y + 52)")
    [void]$sb.AppendLine("W=$($cellW - 10)")
    [void]$sb.AppendLine("H=15")
    [void]$sb.AppendLine("ClipString=1")
    [void]$sb.AppendLine("StringAlign=CenterTop")
    [void]$sb.AppendLine("FontFace=#FontMono#")
    [void]$sb.AppendLine("FontSize=7")
    [void]$sb.AppendLine("FontColor=#TextPrimary#")
    [void]$sb.AppendLine("AntiAlias=1")
    [void]$sb.AppendLine("Text=$safeTip")
    [void]$sb.AppendLine("")

    $i++
}

[System.IO.File]::WriteAllText($skinFile, $sb.ToString(), [System.Text.Encoding]::Unicode)
Write-Output "Built GamesFolder.ini with $i games (${totalW}x${totalH})!"
