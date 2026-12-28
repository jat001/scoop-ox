if (!(Get-Command Start-Download -ErrorAction SilentlyContinue) -or !$json -or !$cachedir) {
    throw 'This script must be run inside Scoop checkver.'
}
$ProgressPreference = 'SilentlyContinue'
. (Join-Path $PSScriptRoot '..\signed-download.ps1')
. (Join-Path $PSScriptRoot 'common.ps1')

$releaseInfo = Get-QQRelease
if (!$ForceUpdate -and (!$Update -or $releaseInfo.Version -eq $expected_ver)) {
    return @{ Version = $releaseInfo.Version; Matches = @{} }
}

$matchValues = @{}
foreach ($arch in @('64bit', '32bit', 'arm64')) {
    $bareUrl = $releaseInfo.Urls[$arch]
    $fileHash = Save-InstallerHash $bareUrl (Get-SignedQQUrl $bareUrl) $releaseInfo.Version
    $keySuffix = $arch -replace 'bit$', ''
    $matchValues["url$keySuffix"] = $bareUrl
    $matchValues["hash$keySuffix"] = $fileHash
}

return @{ Version = $releaseInfo.Version; Matches = $matchValues }
