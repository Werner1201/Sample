param([Parameter(Mandatory)] [string]$Revision)
$ErrorActionPreference = 'Stop'
if ($Revision -notmatch '^(v\d+\.\d+\.\d+|[a-f0-9]{40})$') { throw 'Expected vX.Y.Z or a commit SHA' }
$consumer = Join-Path ([IO.Path]::GetTempPath()) ("sample-consumer-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $consumer | Out-Null
Push-Location $consumer
try {
    'Package { name: "consumer" }' | Set-Content package.blood -Encoding Ascii
    @'
namespace consumer

test "import Sample from GitHub" {
    assert sample.position(25, 0, 100, 200) == 50
    assert sample.restore([]) == 0
}
'@ | Set-Content main.blood -Encoding Ascii
    blood.exe pkg add "github:Werner1201/Sample@$Revision" --name sample
    if ($LASTEXITCODE) { throw 'Blood could not resolve the public package' }
    blood.exe test --engine vm
    if ($LASTEXITCODE) { throw 'Consumer test failed' }
} finally { Pop-Location }
