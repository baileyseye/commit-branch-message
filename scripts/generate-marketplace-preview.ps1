Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$outFile = Join-Path $root "docs/marketplace/how-it-works-1200x760.png"
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $outFile) | Out-Null

$width = 1200
$height = 760
$bmp = New-Object System.Drawing.Bitmap($width, $height)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [System.Drawing.Text.TextRenderingHint]::AntiAliasGridFit

$background = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    (New-Object System.Drawing.PointF(0, 0)),
    (New-Object System.Drawing.PointF($width, $height)),
    [System.Drawing.ColorTranslator]::FromHtml("#20252B"),
    [System.Drawing.ColorTranslator]::FromHtml("#15181C"))
$g.FillRectangle($background, 0, 0, $width, $height)

$green = [System.Drawing.ColorTranslator]::FromHtml("#21D789")
$white = [System.Drawing.ColorTranslator]::FromHtml("#F2F4F7")
$gray = [System.Drawing.ColorTranslator]::FromHtml("#AEB6C2")
$muted = [System.Drawing.ColorTranslator]::FromHtml("#7D8792")
$line = [System.Drawing.ColorTranslator]::FromHtml("#343A41")

function New-BoxLines {
    param([string]$Title, [string[]]$Body, [int]$InnerWidth)

    $h = [char]0x2500
    $v = [char]0x2502
    $tl = [char]0x250C
    $tr = [char]0x2510
    $bl = [char]0x2514
    $br = [char]0x2518
    $ml = [char]0x251C
    $mr = [char]0x2524

    $horizontal = [string]$h * $InnerWidth
    $lines = New-Object System.Collections.Generic.List[string]
    $lines.Add($tl + $horizontal + $tr)
    $lines.Add($v + " " + $Title.PadRight($InnerWidth - 1) + $v)
    $lines.Add($ml + $horizontal + $mr)
    foreach ($row in $Body) {
        $lines.Add($v + " " + $row.PadRight($InnerWidth - 1) + $v)
    }
    $lines.Add($bl + $horizontal + $br)
    return $lines.ToArray()
}

$titleFont = New-Object System.Drawing.Font("Segoe UI", 40, [System.Drawing.FontStyle]::Bold)
$subtitleFont = New-Object System.Drawing.Font("Segoe UI", 20, [System.Drawing.FontStyle]::Regular)
$labelFont = New-Object System.Drawing.Font("Segoe UI", 21, [System.Drawing.FontStyle]::Bold)
$monoFont = New-Object System.Drawing.Font("Cascadia Mono", 18, [System.Drawing.FontStyle]::Regular)
$footerFont = New-Object System.Drawing.Font("Segoe UI", 18, [System.Drawing.FontStyle]::Regular)

$titleBrush = New-Object System.Drawing.SolidBrush($white)
$subtitleBrush = New-Object System.Drawing.SolidBrush($gray)
$labelBrush = New-Object System.Drawing.SolidBrush($gray)
$monoBrush = New-Object System.Drawing.SolidBrush($white)
$greenBrush = New-Object System.Drawing.SolidBrush($green)
$mutedBrush = New-Object System.Drawing.SolidBrush($muted)
$linePen = New-Object System.Drawing.Pen($line, 2)

$g.DrawString("Branch Commit Message", $titleFont, $titleBrush, 80, 48)
$g.DrawString("Prefills commit messages with the current Git branch name.", $subtitleFont, $subtitleBrush, 82, 112)
$g.DrawLine($linePen, 80, 162, 1120, 162)

$g.DrawString("Before", $labelFont, $labelBrush, 80, 188)
$g.DrawString("After opening Commit", $labelFont, $labelBrush, 620, 188)

$leftLines = New-BoxLines "Commit Message" @("", "", "", "") 22
$rightLines = New-BoxLines "Commit Message" @("feature/JIRA-123-login", "", "|", "") 30

$lineHeight = 27
$leftX = 80
$rightX = 600
$boxY = 236

for ($i = 0; $i -lt $leftLines.Length; $i++) {
    $g.DrawString($leftLines[$i], $monoFont, $monoBrush, $leftX, $boxY + ($i * $lineHeight))
}

for ($i = 0; $i -lt $rightLines.Length; $i++) {
    $brush = if ($rightLines[$i] -match "feature/JIRA-123-login") { $greenBrush }
             elseif ($rightLines[$i].Contains("|")) { $greenBrush }
             else { $monoBrush }
    $g.DrawString($rightLines[$i], $monoFont, $brush, $rightX, $boxY + ($i * $lineHeight))
}

$g.DrawString("-->", $monoFont, $greenBrush, 482, ($boxY + (3 * $lineHeight)))

$g.DrawString("Generated message", $labelFont, $labelBrush, 80, 486)

$resultLines = @(
    "feature/JIRA-123-login   <- subject: the current branch",
    "                         <- blank line required by Git",
    "|                        <- caret is here, ready for the body"
)

$resultY = 542
for ($i = 0; $i -lt $resultLines.Length; $i++) {
    $brush = if ($resultLines[$i] -match "^feature/") { $greenBrush }
             elseif ($resultLines[$i].StartsWith("|")) { $greenBrush }
             else { $monoBrush }
    $g.DrawString($resultLines[$i], $monoFont, $brush, 80, $resultY + ($i * $lineHeight))
}

$g.DrawLine($linePen, 80, 678, 1120, 678)
$g.DrawString("Works in the Commit tool window and the classic commit dialog.", $footerFont, $mutedBrush, 80, 696)
$footerRight = "No configuration required."
$footerSize = $g.MeasureString($footerRight, $footerFont)
$g.DrawString($footerRight, $footerFont, $greenBrush, (1120 - $footerSize.Width), 696)

$bmp.Save($outFile, [System.Drawing.Imaging.ImageFormat]::Png)

$linePen.Dispose()
$mutedBrush.Dispose()
$greenBrush.Dispose()
$monoBrush.Dispose()
$labelBrush.Dispose()
$subtitleBrush.Dispose()
$titleBrush.Dispose()
$footerFont.Dispose()
$monoFont.Dispose()
$labelFont.Dispose()
$subtitleFont.Dispose()
$titleFont.Dispose()
$background.Dispose()
$g.Dispose()
$bmp.Dispose()

Write-Host "Generated $outFile"
