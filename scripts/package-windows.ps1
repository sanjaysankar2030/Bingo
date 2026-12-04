param(
    [string]$Maven = "mvn",
    [string]$InnoCompiler = "iscc",
    [switch]$SkipInstaller
)

$ErrorActionPreference = "Stop"
$repo = Split-Path -Parent $PSScriptRoot
$pom = [xml](Get-Content (Join-Path $repo "pom.xml"))
$version = ([string]$pom.project.version) -replace "-SNAPSHOT$", ""
$target = Join-Path $repo "target"
$inputDir = Join-Path $target "windows-package\input"
$imageDir = Join-Path $target "windows-package\image"
$outputDir = Join-Path $target "windows-package\installer"

if (-not (Get-Command jpackage -ErrorAction SilentlyContinue)) {
    throw "A JDK with jpackage is required to build the Windows package. Use JDK 21 or newer."
}
if (-not (Get-Command $Maven -ErrorAction SilentlyContinue)) {
    throw "Maven was not found. Install Maven or pass its command with -Maven."
}
if (-not $SkipInstaller -and -not (Get-Command $InnoCompiler -ErrorAction SilentlyContinue)) {
    throw "Inno Setup Compiler (iscc) was not found. Install Inno Setup or pass its path with -InnoCompiler."
}

Push-Location $repo
try {
    Remove-Item $inputDir -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Path $inputDir -Force | Out-Null
    & $Maven -B -DskipTests package dependency:copy-dependencies "-DincludeScope=runtime" "-DoutputDirectory=$inputDir"
    if ($LASTEXITCODE -ne 0) { throw "Maven packaging failed with exit code $LASTEXITCODE." }

    $releaseJar = Join-Path $target "bingo-$version.jar"
    if (-not (Test-Path -LiteralPath $releaseJar)) { throw "Maven did not produce the release JAR: $releaseJar" }
    Copy-Item $releaseJar $inputDir -Force
    Remove-Item $imageDir, $outputDir -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Path $imageDir, $outputDir -Force | Out-Null

    $mainJar = (Get-ChildItem $inputDir -Filter "bingo-*.jar" | Select-Object -First 1).Name
    & jpackage --type app-image --name Bingo --app-version $version --vendor "Bingo" `
        --input $inputDir --main-jar $mainJar --main-class dev.bingo.Main `
        --java-options "--enable-native-access=ALL-UNNAMED" `
        --dest $imageDir --win-console
    if ($LASTEXITCODE -ne 0) { throw "jpackage failed with exit code $LASTEXITCODE." }

    if (-not $SkipInstaller) {
        & $InnoCompiler "/DAppVersion=$version" "/DImageDir=$(Join-Path $imageDir 'Bingo')" `
            "/DOutputDir=$outputDir" "/DSourceRoot=$repo" (Join-Path $PSScriptRoot "..\installer\Bingo.iss")
        if ($LASTEXITCODE -ne 0) { throw "Inno Setup failed with exit code $LASTEXITCODE." }
    }

    if ($SkipInstaller) { Write-Host "Application image created: $(Join-Path $imageDir 'Bingo')" }
    else { Write-Host "Installer created: $(Join-Path $outputDir "Bingo-Setup-$version.exe")" }
}
finally {
    Pop-Location
}
