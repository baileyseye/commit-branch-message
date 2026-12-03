Add-Type -AssemblyName System.Drawing

$root = Split-Path -Parent $PSScriptRoot
$outDir = Join-Path $root "docs/marketplace"
New-Item -ItemType Directory -Force -Path $outDir | Out-Null

function New-RoundedRectPath {
    param([float]$X, [float]$Y, [float]$Width, [float]$Height, [float]$Radius)
    $path = New-Object System.Drawing.Drawing2D.GraphicsPath
    $d = 2 * $Radius
    $path.AddArc($X, $Y, $d, $d, 180, 90)
    $path.AddArc($X + $Width - $d, $Y, $d, $d, 270, 90)
    $path.AddArc($X + $Width - $d, $Y + $Height - $d, $d, $d, 0, 90)
    $path.AddArc($X, $Y + $Height - $d, $d, $d, 90, 90)
    $path.CloseFigure()
    return $path
}

function New-Logo {
    param([int]$Size, [string]$Path)

    $scale = $Size / 40.0
    $bmp = New-Object System.Drawing.Bitmap($Size, $Size)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $g.Clear([System.Drawing.Color]::Transparent)

    $background = New-RoundedRectPath (2 * $scale) (2 * $scale) (36 * $scale) (36 * $scale) (9 * $scale)
    $gradient = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
        (New-Object System.Drawing.PointF(0, 0)),
        (New-Object System.Drawing.PointF($Size, $Size)),
        [System.Drawing.ColorTranslator]::FromHtml("#232A31"),
        [System.Drawing.ColorTranslator]::FromHtml("#161A1F"))
    $g.FillPath($gradient, $background)

    $green = [System.Drawing.ColorTranslator]::FromHtml("#21D789")
    $gray = [System.Drawing.ColorTranslator]::FromHtml("#AEB6C2")

    $branchPen = New-Object System.Drawing.Pen($gray, (2.2 * $scale))
    $branchPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $branchPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $g.DrawLine($branchPen, (10 * $scale), (11 * $scale), (10 * $scale), (29 * $scale))

    $curvePen = New-Object System.Drawing.Pen($green, (2.2 * $scale))
    $curvePen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $curvePen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $curve = New-Object System.Drawing.Drawing2D.GraphicsPath
    $curve.AddBezier(
        (10 * $scale), (24 * $scale),
        (10 * $scale), (20.7 * $scale),
        (12.7 * $scale), (18 * $scale),
        (16 * $scale), (18 * $scale))
    $curve.AddLine((16 * $scale), (18 * $scale), (21 * $scale), (18 * $scale))
    $g.DrawPath($curvePen, $curve)

    $nodeBrush = New-Object System.Drawing.SolidBrush($green)
    $ringPen = New-Object System.Drawing.Pen($gray, (2.2 * $scale))
    $ringBrush = New-Object System.Drawing.SolidBrush([System.Drawing.ColorTranslator]::FromHtml("#1B2026"))
    $g.FillEllipse($ringBrush, (7.4 * $scale), (8.4 * $scale), (5.2 * $scale), (5.2 * $scale))
    $g.DrawEllipse($ringPen, (7.4 * $scale), (8.4 * $scale), (5.2 * $scale), (5.2 * $scale))
    $g.FillEllipse($ringBrush, (7.4 * $scale), (26.4 * $scale), (5.2 * $scale), (5.2 * $scale))
    $g.DrawEllipse($ringPen, (7.4 * $scale), (26.4 * $scale), (5.2 * $scale), (5.2 * $scale))
    $g.FillEllipse($nodeBrush, (18.4 * $scale), (15.4 * $scale), (5.2 * $scale), (5.2 * $scale))

    $barPen = New-Object System.Drawing.Pen($green, (2.4 * $scale))
    $barPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $barPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $g.DrawLine($barPen, (25.6 * $scale), (12.2 * $scale), (33.4 * $scale), (12.2 * $scale))

    $grayBarPen = New-Object System.Drawing.Pen([System.Drawing.ColorTranslator]::FromHtml("#9CA3AF"), (2.4 * $scale))
    $grayBarPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $grayBarPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $g.DrawLine($grayBarPen, (25.6 * $scale), (18.2 * $scale), (31.1 * $scale), (18.2 * $scale))

    $caretPen = New-Object System.Drawing.Pen($green, (2.2 * $scale))
    $caretPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $caretPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $g.DrawLine($caretPen, (34.3 * $scale), (22.5 * $scale), (34.3 * $scale), (29.5 * $scale))

    $bmp.Save($Path, [System.Drawing.Imaging.ImageFormat]::Png)

    $caretPen.Dispose()
    $grayBarPen.Dispose()
    $barPen.Dispose()
    $nodeBrush.Dispose()
    $ringPen.Dispose()
    $ringBrush.Dispose()
    $curvePen.Dispose()
    $curve.Dispose()
    $branchPen.Dispose()
    $gradient.Dispose()
    $background.Dispose()
    $g.Dispose()
    $bmp.Dispose()
}

New-Logo 512 (Join-Path $outDir "logo-512.png")
New-Logo 80 (Join-Path $outDir "logo-80.png")
New-Logo 40 (Join-Path $outDir "logo-40.png")

Write-Host "Generated marketplace logos in $outDir"
