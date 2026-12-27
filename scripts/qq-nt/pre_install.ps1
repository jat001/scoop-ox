$scoopFunctions = 'cache_path', 'check_hash', 'Start-Download'
if (@(Get-Command $scoopFunctions -ErrorAction SilentlyContinue).Count -lt 3) {
    throw 'This script must be run inside Scoop.'
}
. (Join-Path $PSScriptRoot 'common.ps1')
$ProgressPreference = 'SilentlyContinue'

$entry = $manifest.download.$ProcessorArchitecture
if (!$entry.url -or !$entry.hash) {
    throw "QQ NT $ProcessorArchitecture installer URL/hash is missing from manifest download."
}

$downloadUrl = $entry.url
$expectedHash = $entry.hash
$cacheKey = "$downloadUrl#/$expectedHash.7z"
$cachedFile = cache_path $app $version $cacheKey
$archivePath = Join-Path $dir 'dl.7z'
$url = $downloadUrl

if (!(Test-Path -LiteralPath $cachedFile) -or !$use_cache) {
    ensure $cachedir | Out-Null
    $signedUrl = Get-SignedQQUrl $downloadUrl
    Start-Download $signedUrl "$cachedFile.download" $null | Out-Null
    Move-Item "$cachedFile.download" $cachedFile -Force
    $url = $signedUrl
}

if ($check_hash -ne $false) {
    $ok, $err = check_hash $cachedFile $expectedHash $app
    if (!$ok) {
        Remove-Item -LiteralPath $cachedFile -Force -ErrorAction SilentlyContinue
        throw $err
    }
}

Copy-Item -LiteralPath $cachedFile -Destination $archivePath -Force
Expand-7zipArchive -Path $archivePath -DestinationPath $dir -ExtractDir 'Files'
Remove-Item -LiteralPath $archivePath -Force -ErrorAction SilentlyContinue
Remove-Item -LiteralPath (Join-Path $dir 'download.json') -Force -ErrorAction SilentlyContinue
