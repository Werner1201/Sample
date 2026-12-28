param(
    [Parameter(Mandatory)] [string]$Library,
    [Parameter(Mandatory)] [string]$OutDir,
    [Parameter(Mandatory)] [string]$BloodSource,
    [string]$Sdk = "$env:USERPROFILE\AppData\Local\Android\Sdk"
)
$ErrorActionPreference = 'Stop'

$libraryPath = (Resolve-Path -LiteralPath $Library).Path
$outputPath = [IO.Path]::GetFullPath($OutDir)
$tools = Join-Path $Sdk 'build-tools\35.0.0'
$android = Join-Path $Sdk 'platforms\android-35\android.jar'
$manifest = Join-Path $PSScriptRoot 'AndroidManifest.xml'
foreach ($file in @(
    $libraryPath,
    (Join-Path $tools 'aapt.exe'),
    (Join-Path $tools 'zipalign.exe'),
    (Join-Path $tools 'apksigner.bat'),
    $android,
    $manifest,
    (Get-Command keytool.exe).Source
)) {
    if (!(Test-Path -LiteralPath $file -PathType Leaf)) {
        throw "Required file not found: $file"
    }
}

New-Item -ItemType Directory -Force -Path $outputPath | Out-Null
$unsigned = Join-Path $outputPath 'sample-unsigned.apk'
$aligned = Join-Path $outputPath 'sample-aligned.apk'
$apk = Join-Path $outputPath 'sample.apk'
$key = Join-Path $outputPath '.sample-debug.keystore'
$libDir = Join-Path $outputPath 'lib\arm64-v8a'
$packedLib = Join-Path $libDir 'libsample.so'
New-Item -ItemType Directory -Force -Path $libDir | Out-Null
Copy-Item -LiteralPath $libraryPath -Destination $packedLib -Force

function Invoke-Checked([string]$Tool, [string[]]$Arguments) {
    & $Tool @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Tool failed with exit code $LASTEXITCODE" }
}

Invoke-Checked (Join-Path $tools 'aapt.exe') @(
    'package', '-f', '-M', $manifest, '-I', $android, '-F', $unsigned
)
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::Open(
    $unsigned,
    [IO.Compression.ZipArchiveMode]::Update
)
try {
    foreach ($notice in 'LICENSE','THIRD-PARTY-NOTICES.md','UNICODE-LICENSE.txt') {
        [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $archive, (Join-Path $BloodSource $notice), "assets/licenses/blood/$notice"
        ) | Out-Null
    }
    [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
        $archive, "$PSScriptRoot\..\..\LICENSE", 'assets/licenses/sample/LICENSE'
    ) | Out-Null
    [IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
        $archive,
        $packedLib,
        'lib/arm64-v8a/libsample.so',
        [IO.Compression.CompressionLevel]::NoCompression
    ) | Out-Null
} finally {
    $archive.Dispose()
}

Invoke-Checked (Join-Path $tools 'zipalign.exe') @(
    '-f', '-P', '16', '4', $unsigned, $aligned
)
if (!(Test-Path -LiteralPath $key)) {
    Invoke-Checked (Get-Command keytool.exe).Source @(
        '-genkeypair', '-keystore', $key, '-storepass', 'android',
        '-alias', 'androiddebugkey', '-keypass', 'android',
        '-dname', 'CN=Android Debug,O=Android,C=US',
        '-keyalg', 'RSA', '-keysize', '2048', '-validity', '10000'
    )
}
Invoke-Checked (Join-Path $tools 'apksigner.bat') @(
    'sign', '--ks', $key, '--ks-pass', 'pass:android',
    '--key-pass', 'pass:android', '--out', $apk, $aligned
)
Invoke-Checked (Join-Path $tools 'apksigner.bat') @('verify', '--verbose', $apk)
Invoke-Checked (Join-Path $tools 'zipalign.exe') @(
    '-c', '-P', '16', '4', $apk
)
$entries = [IO.Compression.ZipFile]::OpenRead($apk)
try {
    $dex = @($entries.Entries | Where-Object FullName -Match '^classes(\d*)\.dex$')
    if ($dex.Count) { throw 'NativeActivity APK unexpectedly contains DEX code.' }
    if (!$entries.GetEntry('lib/arm64-v8a/libsample.so')) {
        throw 'APK is missing lib/arm64-v8a/libsample.so.'
    }
} finally {
    $entries.Dispose()
}
Write-Output "APK: $apk"
