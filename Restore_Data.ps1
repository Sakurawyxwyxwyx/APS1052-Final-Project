$ErrorActionPreference = "Stop"

$target = Join-Path $PSScriptRoot "Merve_Updated_Data.zip"
$expected = "174af55af2e59f32d217bca3489ca3a71bca017e6103c7dca05ba9753e73b118"

$parts = @(1..5 | ForEach-Object {
    Join-Path $PSScriptRoot ("data\Merve_Updated_Data.zip.{0:D3}" -f $_)
})

foreach ($part in $parts) {
    if (!(Test-Path $part)) {
        throw "Missing file: $part"
    }
}

$output = [System.IO.File]::Create($target)
try {
    foreach ($part in $parts) {
        $inputFile = [System.IO.File]::OpenRead($part)
        try {
            $inputFile.CopyTo($output)
        } finally {
            $inputFile.Dispose()
        }
    }
} finally {
    $output.Dispose()
}

$hash = (Get-FileHash $target -Algorithm SHA256).Hash

if ($hash -ne $expected) {
    throw "Checksum mismatch!"
}

Write-Host "ZIP restored successfully. SHA256 verified."
