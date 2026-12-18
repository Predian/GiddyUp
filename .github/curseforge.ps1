$ErrorActionPreference = 'Stop'
$api = 'https://wow.curseforge.com/api'
$gameVersion = '1.60.1'
$toc = Get-Content -Raw -LiteralPath 'GiddyUp/GiddyUp.toc'
if ($toc -notmatch '(?m)^## Version: (\d+\.\d+\.\d+)\s*$') { throw 'Missing version' }
$version = $Matches[1]
if ($toc -notmatch '(?m)^## Interface: 16001\s*$') {
    throw 'Review the target Forever game version before changing the interface.'
}
$publish = $env:GITHUB_EVENT_NAME -eq 'push'
if ($publish) {
    if ($env:GITHUB_REF -cne "refs/tags/v$version") { throw 'Tag must match the TOC version' }
    if ([version]$version -le [version]'1.4.3') { throw '1.4.3 was submitted manually' }
    if ($env:GITHUB_RUN_ATTEMPT -ne '1') { throw 'Check the CurseForge file list before retrying an upload manually.' }
}
$heading = [regex]::Escape("## Changelog for $version")
$notes = [regex]::Match((Get-Content -Raw -LiteralPath 'CurseForge.md'), "(?ms)^$heading[ \t]*\r?\n(.+?)(?=^## |\z)").Groups[1].Value.Trim()
if (-not $notes) { throw 'Missing release notes in CurseForge.md' }
$file = Get-Item -LiteralPath "GiddyUp-$version.zip"
$archive = [IO.Compression.ZipFile]::OpenRead($file.FullName)
try {
    $expected = 'GiddyUp/GiddyUp.lua','GiddyUp/GiddyUp.toc','GiddyUp/Logo.tga','GiddyUp/LICENSE'
    if (Compare-Object $expected $archive.Entries.FullName -CaseSensitive) { throw 'Unexpected ZIP layout' }
} finally { $archive.Dispose() }
if (-not $env:CURSEFORGE_TOKEN) { throw 'CURSEFORGE_TOKEN is missing' }
$headers = @{ 'X-Api-Token' = $env:CURSEFORGE_TOKEN }
$versions = Invoke-RestMethod -Uri "$api/game/versions" -Headers $headers -MaximumRedirection 0 -TimeoutSec 45
$matchesForGame = @($versions | Where-Object { $_.name -eq $gameVersion })
if ($matchesForGame.Count -ne 1 -or -not $matchesForGame[0].id) { throw "Expected one WoW version named $gameVersion" }
$metadata = @{
    displayName = "Giddy Up! v$version"
    gameVersions = @([int]$matchesForGame[0].id)
    releaseType = 'release'
    changelogType = 'markdown'
    changelog = $notes
    isMarkedForManualRelease = $false
} | ConvertTo-Json -Compress
Write-Host "Validated $($file.Name) for Forever $gameVersion (version ID $($matchesForGame[0].id))."
if (-not $publish) {
    Write-Host 'Preflight passed. No file submitted.'
    return
}
$result = Invoke-RestMethod -Method Post -Uri "$api/projects/1884359/upload-file" -Headers $headers -MaximumRedirection 0 -TimeoutSec 120 -Form @{metadata=$metadata;file=$file}
if (-not $result.id) { throw 'Missing file ID. Check the CurseForge dashboard before retrying.' }
Write-Host "Submitted CurseForge file $($result.id) for moderation."
