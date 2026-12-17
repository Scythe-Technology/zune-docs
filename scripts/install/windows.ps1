#Requires -Version 5.1
param(
    [string]$Tag = ""
)

$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12

$Repo = "Scythe-Technology/zune"
$GitHub = "https://github.com"

$ZuneDir = Join-Path $env:USERPROFILE ".zune"
$RuntimeDir = Join-Path $ZuneDir "runtime"

$Arch = switch ($env:PROCESSOR_ARCHITECTURE) {
    "AMD64" { "x86_64" }
    "ARM64" { "aarch64" }
    default { throw "unsupported architecture: $env:PROCESSOR_ARCHITECTURE" }
}

$Platform = "windows-$Arch-gnu"
$AssetName = "zune-$Platform.zip"

if ($Tag -ne "") {
    $DownloadUrl = "$GitHub/$Repo/releases/download/$Tag/$AssetName"
    $Version = $Tag
} else {
    $LatestUrl = "$GitHub/$Repo/releases/latest/download/$AssetName"
    $Request = [System.Net.WebRequest]::Create($LatestUrl)
    $Request.AllowAutoRedirect = $false
    $Response = $Request.GetResponse()
    $DownloadUrl = $Response.Headers["Location"]
    $Response.Close()

    if ($DownloadUrl -match "/releases/download/([^/]+)/") {
        $Version = $Matches[1]
    } else {
        throw "no release asset found for $Platform"
    }
}

New-Item -ItemType Directory -Path $ZuneDir -Force | Out-Null

$TempZip = Join-Path $env:TEMP "zune-install-$PID.zip"
$TempDir = Join-Path $ZuneDir ".runtime.$PID.tmp"

Write-Host "installing zune $Version ($Platform)..."

try {
    Invoke-WebRequest -Uri $DownloadUrl -OutFile $TempZip -UseBasicParsing

    if (Test-Path -LiteralPath $TempDir) { Remove-Item -LiteralPath $TempDir -Recurse -Force }
    Expand-Archive -Path $TempZip -DestinationPath $TempDir -Force

    if (-not (Test-Path -LiteralPath (Join-Path $TempDir "zune.exe"))) {
        throw "zune.exe not found inside the zip"
    }

    if (Test-Path -LiteralPath $RuntimeDir) {
        Remove-Item -LiteralPath $RuntimeDir -Recurse -Force
    }
    Move-Item -LiteralPath $TempDir -Destination $RuntimeDir
}
finally {
    if (Test-Path -LiteralPath $TempZip) { Remove-Item -LiteralPath $TempZip -Force -ErrorAction SilentlyContinue }
    if (Test-Path -LiteralPath $TempDir) { Remove-Item -LiteralPath $TempDir -Recurse -Force -ErrorAction SilentlyContinue }
}

Write-Host "installed zune $Version ($Platform)"
Write-Host "  path: $(Join-Path $RuntimeDir 'zune.exe')"

$UserPath = [Environment]::GetEnvironmentVariable("Path", "User")
$Entries = if ([string]::IsNullOrEmpty($UserPath)) { @() } else { $UserPath -split ";" }
$HasPath = $Entries | Where-Object { $_.TrimEnd("\") -ieq $RuntimeDir }
if (-not $HasPath) {
    $NewPath = if ([string]::IsNullOrEmpty($UserPath)) { $RuntimeDir } else { "$UserPath;$RuntimeDir" }
    [Environment]::SetEnvironmentVariable("Path", $NewPath, "User")
    Write-Host "added $RuntimeDir to your user PATH"
    Write-Host "restart your terminal for the PATH change to take effect"
}
