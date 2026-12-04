$ErrorActionPreference = "Stop"
Set-Location -LiteralPath $PSScriptRoot

$version = "26.3"
$manifestUrl = "https://piston-meta.mojang.com/mc/game/version_manifest_v2.json"
$jarPath = Join-Path $PSScriptRoot "server.jar"

Write-Host "Reading Mojang's official version manifest..."
$manifest = Invoke-RestMethod -Uri $manifestUrl
$versionEntry = $manifest.versions | Where-Object { $_.id -eq $version -and $_.type -eq "release" } | Select-Object -First 1
if (-not $versionEntry) { throw "Minecraft release $version was not found in Mojang's version manifest." }

$versionInfo = Invoke-RestMethod -Uri $versionEntry.url
$serverDownload = $versionInfo.downloads.server
if (-not $serverDownload.url -or -not $serverDownload.sha1 -or -not $serverDownload.size) {
    throw "Mojang's manifest did not provide complete server download metadata."
}

if (Test-Path -LiteralPath $jarPath) {
    $existingHash = (Get-FileHash -LiteralPath $jarPath -Algorithm SHA1).Hash.ToLowerInvariant()
    if ($existingHash -eq $serverDownload.sha1.ToLowerInvariant()) {
        Write-Host "Existing server.jar matches Mojang's checksum."
    } else {
        Write-Host "Existing server.jar does not match Mojang's checksum; replacing it."
        Remove-Item -LiteralPath $jarPath -Force
    }
}

if (-not (Test-Path -LiteralPath $jarPath)) {
    Write-Host "Downloading the official Minecraft $version server..."
    Invoke-WebRequest -Uri $serverDownload.url -OutFile $jarPath -UseBasicParsing
}

$actualSize = (Get-Item -LiteralPath $jarPath).Length
if ($actualSize -ne [int64]$serverDownload.size) {
    Remove-Item -LiteralPath $jarPath -Force
    throw "Download size mismatch. Expected $($serverDownload.size) bytes; received $actualSize. The file was deleted."
}

$actualHash = (Get-FileHash -LiteralPath $jarPath -Algorithm SHA1).Hash.ToLowerInvariant()
$expectedHash = $serverDownload.sha1.ToLowerInvariant()
if ($actualHash -ne $expectedHash) {
    Remove-Item -LiteralPath $jarPath -Force
    throw "SHA-1 mismatch. Expected $expectedHash; received $actualHash. The file was deleted."
}
Write-Host "Verified official Mojang server.jar (SHA-1: $actualHash)."

$propertiesPath = Join-Path $PSScriptRoot "server.properties"
if (-not (Test-Path -LiteralPath $propertiesPath)) {
    @'
# Minecraft 26.3 server settings
server-port=25565
server-ip=
online-mode=true
white-list=true
enforce-whitelist=true
enable-rcon=false
enable-query=false
max-players=5
motd=Private Minecraft 26.3 Server
view-distance=8
simulation-distance=6
difficulty=normal
gamemode=survival
pvp=true
spawn-protection=16
'@ | Set-Content -LiteralPath $propertiesPath -Encoding ASCII
}

$eulaPath = Join-Path $PSScriptRoot "eula.txt"
if (-not (Test-Path -LiteralPath $eulaPath)) {
    Write-Host ""
    Write-Host "Read the Minecraft EULA at https://www.minecraft.net/eula"
    $answer = Read-Host "Do you agree to the EULA? Type Y to accept"
    if ($answer -cne "Y" -and $answer -cne "y") {
        Write-Host "EULA not accepted. Setup stopped."
        exit 2
    }
    "eula=true" | Set-Content -LiteralPath $eulaPath -Encoding ASCII
}

Write-Host ""
Write-Host "Installation complete. Run START-SERVER.bat to launch the server."
