param(
    [Parameter(Mandatory = $true)]
    [ValidateSet("psmux", "pi", "codex", "agy", "opencode")]
    [string]$Tool
)

$ErrorActionPreference = "Stop"
$logDirectory = Join-Path $env:LOCALAPPDATA "Bingo"
$logFile = Join-Path $logDirectory "installer-tools.log"
New-Item -ItemType Directory -Path $logDirectory -Force | Out-Null

function Write-InstallLog([string]$Message) {
    Add-Content -LiteralPath $logFile -Value "$(Get-Date -Format o) $Message"
}

function Show-InstallFailure([string]$Message) {
    Write-InstallLog "FAILED: $Message"
    Add-Type -AssemblyName System.Windows.Forms
    [System.Windows.Forms.MessageBox]::Show(
        "$Message`n`nBingo is installed. You can install this tool later using the command shown in the log:`n$logFile",
        "Bingo component installation failed",
        [System.Windows.Forms.MessageBoxButtons]::OK,
        [System.Windows.Forms.MessageBoxIcon]::Warning
    ) | Out-Null
}

function Test-WinGetPackageInstalled([string]$PackageId) {
    $winget = Get-Command winget.exe -ErrorAction SilentlyContinue
    if (-not $winget) { throw "WinGet is unavailable. Install App Installer from Microsoft Store and retry." }

    $listing = & $winget.Source list --exact --id $PackageId --source winget `
        --accept-source-agreements --disable-interactivity 2>&1 | Out-String
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        Write-InstallLog "WinGet package check returned exit code $exitCode; proceeding with installation."
        return $false
    }
    return $listing -match [regex]::Escape($PackageId)
}

try {
    Write-InstallLog "Installing $Tool"
    if ($Tool -eq "pi") {
        if (Get-Command pi -ErrorAction SilentlyContinue) {
            Write-InstallLog "Pi is already available; skipping installation."
            exit 0
        }
        Write-InstallLog 'Pi install command: powershell -ExecutionPolicy Bypass -Command "irm https://pi.dev/install.ps1 | iex"'
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $response = Invoke-WebRequest -Uri "https://pi.dev/install.ps1" -UseBasicParsing
        if ($response.StatusCode -ne 200 -or [string]::IsNullOrWhiteSpace($response.Content)) {
            throw "Pi's official installer returned no script."
        }
        Invoke-Expression $response.Content
        Write-InstallLog "Pi installer completed."
        exit 0
    }

    $packageId = switch ($Tool) {
        "psmux" { "marlocarlo.psmux" }
        "codex" { "OpenAI.Codex" }
        "agy" { "Google.AntigravityCLI" }
        "opencode" { "Anomaly.OpenCode" }
    }
    $commandName = switch ($Tool) {
        "psmux" { "psmux" }
        "codex" { "codex" }
        "agy" { "agy" }
        "opencode" { "opencode" }
    }
    if (Get-Command $commandName -ErrorAction SilentlyContinue) {
        Write-InstallLog "$Tool command is already available; skipping installation."
        exit 0
    }
    if (Test-WinGetPackageInstalled $packageId) {
        Write-InstallLog "$packageId is already installed; skipping installation."
        exit 0
    }
    Write-InstallLog "WinGet command: winget install --exact --id $packageId --source winget"
    $winget = Get-Command winget.exe -ErrorAction SilentlyContinue
    & $winget.Source install --exact --id $packageId --source winget `
        --accept-source-agreements --accept-package-agreements --disable-interactivity --silent 2>&1 |
        ForEach-Object { Write-InstallLog ([string]$_) }
    if ($LASTEXITCODE -ne 0) { throw "WinGet could not install $packageId (exit code $LASTEXITCODE)." }
    Write-InstallLog "$packageId installed."
}
catch {
    Show-InstallFailure $_.Exception.Message
}
