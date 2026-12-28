param(
    [string]$App = "$PSScriptRoot\example\counter.blood",
    [string]$BloodSource = $env:BLOOD_SOURCE,
    [string]$Sdk = $env:ANDROID_HOME,
    [string]$Ndk = $env:ANDROID_NDK_HOME,
    [string]$Compiler,
    [string]$OutDir = "$PSScriptRoot\build\android"
)
$ErrorActionPreference = 'Stop'
$parent = Split-Path $PSScriptRoot
if (!$BloodSource) { $BloodSource = "$parent\.cache\upstream-026" }
if (!$Sdk) { $Sdk = "$env:USERPROFILE\AppData\Local\Android\Sdk" }
if (!$Ndk) { $Ndk = "$parent\android-ndk-r28c" }
if (!$Compiler) {
    $Compiler = "$parent\bin\blood.exe"
    if (!(Test-Path $Compiler)) { $Compiler = (Get-Command blood.exe).Source }
}
& "$PSScriptRoot\platform\android\build.ps1" -App $App -BloodSource $BloodSource -Sdk $Sdk -Ndk $Ndk -Compiler $Compiler -OutDir $OutDir
