$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$toc = Join-Path $PSScriptRoot 'GiddyUp/GiddyUp.toc'
$version = (Select-String -LiteralPath $toc -Pattern '^## Version: (\d+\.\d+\.\d+)$').Matches.Groups[1].Value
if (-not $version) { throw 'Missing addon version' }
$target = Join-Path $PSScriptRoot "GiddyUp-$version.zip"
$files = @('GiddyUp/GiddyUp.lua', 'GiddyUp/GiddyUp.toc', 'GiddyUp/Logo.tga', 'LICENSE')
$stream = [IO.File]::Open($target, [IO.FileMode]::CreateNew)
try {
    $zip = [IO.Compression.ZipArchive]::new($stream, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($file in $files) {
            $entry = 'GiddyUp/' + [IO.Path]::GetFileName($file)
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, (Join-Path $PSScriptRoot $file), $entry)
        }
    } finally { $zip.Dispose() }
} finally { $stream.Dispose() }
Write-Output $target
