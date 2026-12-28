$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$out = Join-Path $PSScriptRoot 'dist'
New-Item -ItemType Directory -Force -Path $out | Out-Null
$zip = Join-Path $out 'Sample.zip'
$paths = @('README.md','README.pt-BR.md','LICENSE','API.md','API.pt-BR.md','AGENTS.md','CI.md','CI.pt-BR.md','.gitignore','package.blood','build.ps1','package.ps1')
foreach ($dir in 'native','platform/android','example') {
    $base = Join-Path $PSScriptRoot $dir
    foreach ($file in Get-ChildItem -LiteralPath $base -File) {
        if ($file.Extension -in '.blood','.ps1','.xml') { $paths += "$dir/$($file.Name)" }
    }
}
$stream = [IO.File]::Create($zip)
try {
    $archive = [IO.Compression.ZipArchive]::new($stream,[IO.Compression.ZipArchiveMode]::Update)
    try {
        foreach ($path in ($paths | Sort-Object)) {
            $entry = [IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive,(Join-Path $PSScriptRoot $path),$path)
            $entry.LastWriteTime = [DateTimeOffset]::new(2000,1,1,0,0,0,[TimeSpan]::Zero)
        }
    } finally { $archive.Dispose() }
} finally { $stream.Dispose() }
$sha = [Security.Cryptography.SHA256]::Create()
try {
    $digest = [BitConverter]::ToString($sha.ComputeHash([IO.File]::ReadAllBytes($zip))).Replace('-','').ToLowerInvariant()
} finally { $sha.Dispose() }
"$digest  Sample.zip" | Set-Content -Encoding Ascii -LiteralPath "$out\SHA256SUMS.txt"
Write-Output "$zip ($digest)"
