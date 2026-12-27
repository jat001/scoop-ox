if (!(Get-Command Start-Download -ErrorAction SilentlyContinue) -or !$json -or !$cachedir) {
    throw 'This script must be run inside Scoop checkver.'
}
. (Join-Path $PSScriptRoot 'common.ps1')
$ProgressPreference = 'SilentlyContinue'

$releaseInfo = Get-DSRelease
if (!$ForceUpdate -and (!$Update -or $releaseInfo.Version -eq $expected_ver)) {
    return @{ Version = $releaseInfo.Version; Matches = @{} }
}

$downloadUrl = $releaseInfo.Url
ensure $cachedir | Out-Null
$archivePath = Join-Path $cachedir "netease-ds.$([guid]::NewGuid()).download"
try {
    Start-Download $releaseInfo.SignedUrl $archivePath $null | Out-Null
    $hashResult = Get-FileHash -LiteralPath $archivePath -Algorithm SHA256 -ErrorAction Stop
    $fileHash = $hashResult.Hash.ToLowerInvariant()
    $cachePath = cache_path $app $releaseInfo.Version "$downloadUrl#/$fileHash.7z"
    Move-Item -LiteralPath $archivePath -Destination $cachePath -Force -ErrorAction Stop
} catch {
    Remove-Item -LiteralPath $archivePath -Force -ErrorAction SilentlyContinue
    throw
}

return @{
    Version = $releaseInfo.Version
    Matches = @{
        url64  = $downloadUrl
        hash64 = $fileHash
    }
}
