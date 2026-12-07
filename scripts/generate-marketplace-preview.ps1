param(
    [int]$FrameStepMs = 80,
    [switch]$SkipGif
)

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
$work = Join-Path $root "build/marketplace-preview"
$framesDir = Join-Path $work "frames"
$fontDir = Join-Path $work "fonts"
$docsDir = Join-Path $root "docs/marketplace"
$template = Join-Path $PSScriptRoot "marketplace/preview.html"
$gifBuilder = Join-Path $PSScriptRoot "marketplace/build_gif.py"
$logo = Join-Path $docsDir "logo-40.png"
$staticOut = Join-Path $docsDir "before-after-1200x760.png"
$gifOut = Join-Path $docsDir "before-after.gif"

New-Item -ItemType Directory -Force -Path $work, $framesDir, $fontDir, $docsDir | Out-Null

function Find-Executable {
    param([string[]]$Candidates, [string]$Name)

    foreach ($candidate in $Candidates) {
        if ($candidate -and (Test-Path $candidate)) {
            return $candidate
        }
    }

    throw "Cannot find $Name. Install Google Chrome or Microsoft Edge and rerun the script."
}

$chrome = Find-Executable -Name "Google Chrome" -Candidates @(
    (Join-Path $env:ProgramFiles "Google\Chrome\Application\chrome.exe"),
    (Join-Path ${env:ProgramFiles(x86)} "Google\Chrome\Application\chrome.exe"),
    (Join-Path $env:ProgramFiles "Microsoft\Edge\Application\msedge.exe"),
    (Join-Path ${env:ProgramFiles(x86)} "Microsoft\Edge\Application\msedge.exe")
)

$python = $null
if (Get-Command py -ErrorAction SilentlyContinue) {
    $candidate = & py -3 -c "import sys; print(sys.executable)" 2>$null
    if ($LASTEXITCODE -eq 0 -and $candidate) {
        $python = $candidate.Trim()
    }
}
if (-not $python) {
    $candidate = Get-Command python -ErrorAction SilentlyContinue
    if ($candidate) {
        $python = $candidate.Source
    }
}
if (-not $python) {
    throw "Python 3 is required to build the GIF. Install it and rerun the script."
}

if (-not $SkipGif) {
    & $python -c "import PIL" 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw "Pillow is required to build the GIF. Run: py -3 -m pip install pillow"
    }
}

function Get-GoogleFont {
    param([string]$Family, [int]$Weight, [string]$FileName)

    $target = Join-Path $fontDir $FileName
    if (Test-Path $target) {
        return
    }

    $cssUrl = "https://fonts.googleapis.com/css2?family=${Family}:wght@$Weight&display=swap"
    $css = (Invoke-WebRequest -UseBasicParsing -Uri $cssUrl -UserAgent "Mozilla/4.0").Content
    $match = [regex]::Match($css, 'src:\s*url\((https://[^)]+?\.(?:ttf|woff2))\)')
    if (-not $match.Success) {
        throw "Cannot resolve the $Family $Weight font URL"
    }

    Invoke-WebRequest -UseBasicParsing -Uri $match.Groups[1].Value -OutFile $target
}

Get-GoogleFont -Family "Inter" -Weight 400 -FileName "Inter-Regular.ttf"
Get-GoogleFont -Family "Inter" -Weight 500 -FileName "Inter-Medium.ttf"
Get-GoogleFont -Family "Inter" -Weight 600 -FileName "Inter-SemiBold.ttf"
Get-GoogleFont -Family "Roboto+Mono" -Weight 400 -FileName "RobotoMono-Regular.ttf"
Get-GoogleFont -Family "Roboto+Mono" -Weight 500 -FileName "RobotoMono-Medium.ttf"

Copy-Item $template (Join-Path $work "preview.html") -Force
Copy-Item $logo (Join-Path $work "logo-40.png") -Force

$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 0)
$listener.Start()
$port = $listener.LocalEndpoint.Port
$listener.Stop()
$baseUrl = "http://127.0.0.1:$port/preview.html"

$profileDir = Join-Path $work "chrome-profile"
Remove-Item -Recurse -Force $profileDir -ErrorAction SilentlyContinue

$server = Start-Process -FilePath $python `
    -ArgumentList @("-m", "http.server", $port, "--bind", "127.0.0.1") `
    -WorkingDirectory $work -PassThru -WindowStyle Hidden

function Invoke-Screenshot {
    param([string]$Url, [string]$OutFile)

    $arguments = @(
        "--headless=new",
        "--disable-gpu",
        "--hide-scrollbars",
        "--force-device-scale-factor=1",
        "--window-size=1200,760",
        "--disable-extensions",
        "--no-first-run",
        "--no-default-browser-check",
        "--disable-background-networking",
        "--user-data-dir=$profileDir",
        "--screenshot=$OutFile",
        $Url
    )

    # Chrome reports the written file on stderr; do not let PowerShell treat that
    # as a terminating NativeCommandError.
    $previousErrorAction = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    try {
        & $chrome @arguments 2>$null | Out-Null
    } finally {
        $ErrorActionPreference = $previousErrorAction
    }

    if (-not (Test-Path $OutFile) -or (Get-Item $OutFile).Length -lt 10000) {
        throw "Chrome did not render $Url"
    }
}

try {
    $ready = $false
    for ($attempt = 0; $attempt -lt 40; $attempt++) {
        Start-Sleep -Milliseconds 250
        try {
            $response = Invoke-WebRequest -UseBasicParsing -Uri $baseUrl -TimeoutSec 1
            if ($response.StatusCode -eq 200) {
                $ready = $true
                break
            }
        } catch {
        }
    }
    if (-not $ready) {
        throw "The preview server did not start on port $port"
    }

    if (-not $SkipGif) {
        Write-Host "Rendering frames..."
        Get-ChildItem $framesDir -Filter "frame-*.png" -ErrorAction SilentlyContinue | Remove-Item -Force
        for ($time = 0; $time -lt 7500; $time += $FrameStepMs) {
            $frame = Join-Path $framesDir ("frame-{0:D4}.png" -f $time)
            Invoke-Screenshot -Url "$baseUrl`?t=$time" -OutFile $frame
        }
    }

    Write-Host "Rendering the static preview..."
    $staticTmp = Join-Path $work "before-after-1200x760.png"
    Invoke-Screenshot -Url "$baseUrl`?mode=after" -OutFile $staticTmp
    Copy-Item $staticTmp $staticOut -Force

    if (-not $SkipGif) {
        Write-Host "Assembling the GIF..."
        & $python $gifBuilder --frames $framesDir --out $gifOut --step $FrameStepMs
        if ($LASTEXITCODE -ne 0) {
            throw "GIF assembly failed"
        }
    }
} finally {
    if ($server -and -not $server.HasExited) {
        Stop-Process -Id $server.Id -Force
    }
    Remove-Item -Recurse -Force $profileDir -ErrorAction SilentlyContinue
}

Write-Host "Static preview: $staticOut"
if (-not $SkipGif) {
    Write-Host "Animated preview: $gifOut"
}
