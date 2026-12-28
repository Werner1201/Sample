param([string]$App, [string]$BloodSource, [string]$Sdk, [string]$Ndk, [string]$Compiler, [string]$OutDir)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path "$PSScriptRoot\..\..").Path
$source = (Resolve-Path $BloodSource).Path
$ndk = (Resolve-Path $Ndk).Path
$compiler = (Resolve-Path $Compiler).Path
$out = [IO.Path]::GetFullPath($OutDir)
$workspace = "$out\stage"
$project = "$workspace\app"
$kit = "$workspace\kit"
$ui = "$source\pkg\ui"
if (!(Test-Path "$ui\android\host\native_activity.c")) { throw "Expected the Blood v0.0.26 source tree in $source" }
if (!(Test-Path "$ndk\toolchains\llvm\prebuilt\windows-x86_64\bin\clang.exe")) { throw "Invalid NDK: $ndk" }
New-Item -ItemType Directory -Force -Path "$project\android","$project\mac","$kit\native" | Out-Null
# Only stage the official UI packages and their v0.0.26 dependencies.
New-Item -ItemType Directory -Force -Path "$workspace\pkg" | Out-Null
foreach ($package in 'ui','abi','color','gpu','motion','verify') {
    if (!(Test-Path "$workspace\pkg\$package\package.blood")) {
        Copy-Item "$source\pkg\$package" "$workspace\pkg" -Recurse
    }
}
'Workspace { members: ["app", "kit", "pkg/abi", "pkg/color", "pkg/gpu", "pkg/motion", "pkg/verify", "pkg/ui", "pkg/ui/android", "pkg/ui/authority", "pkg/ui/doc", "pkg/ui/handoff", "pkg/ui/render_plan", "pkg/ui/tokens"] }' | Set-Content -Encoding Ascii "$workspace\workspace.blood"
Copy-Item "$root\package.blood" $kit
Copy-Item "$root\native\*.blood" "$kit\native"
Copy-Item "$ui\android\AndroidApp.h" "$project\android"
Copy-Item "$ui\android\host" "$project\android" -Recurse -Force
Copy-Item "$ui\*.h" $project
Copy-Item "$ui\mac\ui_types.h" "$project\mac"
Copy-Item "$PSScriptRoot\*.blood" $project -Force
Copy-Item -LiteralPath $App -Destination "$project\main.blood" -Force
$oldLocal = $env:LOCALAPPDATA
$oldNdk = $env:ANDROID_NDK_HOME
$oldCc = $env:BLOOD_CC
Push-Location $workspace
try {
    $env:LOCALAPPDATA = "$out\cache"
    $env:ANDROID_NDK_HOME = $ndk
    $env:BLOOD_CC = "$ndk\toolchains\llvm\prebuilt\windows-x86_64\bin\clang.exe"
    & $compiler test sample_app --engine vm
    if ($LASTEXITCODE) { throw "App tests failed" }
    & $compiler build sample_app --target android-arm64 --emit cdylib -o "$out\libsample.so"
    if ($LASTEXITCODE) { throw "Blood failed ($LASTEXITCODE)" }
} finally {
    Pop-Location
    $env:LOCALAPPDATA = $oldLocal
    $env:ANDROID_NDK_HOME = $oldNdk
    $env:BLOOD_CC = $oldCc
}
$symbols = & "$ndk\toolchains\llvm\prebuilt\windows-x86_64\bin\llvm-nm.exe" -D --defined-only "$out\libsample.so"
if ($LASTEXITCODE -or !($symbols -match ' ANativeActivity_onCreate$')) {
    throw 'The shared library is missing the NativeActivity entry point.'
}
& "$PSScriptRoot\apk.ps1" -Library "$out\libsample.so" -OutDir $out -Sdk $Sdk -BloodSource $source
