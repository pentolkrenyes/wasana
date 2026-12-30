param(
    [string]$ApkPath = "mobile\build\app\outputs\flutter-apk\app-release.apk",
    [string]$OutputDir = "",
    [int]$MinimumSupportedVersionCode = 1,
    [switch]$MandatoryUpdate,
    [string[]]$ReleaseNotes = @(
        "Menambahkan fitur pemeriksaan pembaruan aplikasi otomatis dan manual langsung dari WASANA.",
        "Menyediakan dukungan distribusi Direct APK resmi melalui https://wasana.web.id/download/.",
        "Peningkatan stabilitas aplikasi dan navigasi Android."
    ),
    [switch]$AllowSameVersion,
    [switch]$SyncWebsiteManifest
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$ExpectedPackageName = "com.wasana.wasana_mobile"
$ExpectedSigningSha256 = "1868ea75d7ef021b5597fbe32b35a8089a6e330ba32a2810de681f2f76089175"

$RepoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$ResolvedApkPath = if ([System.IO.Path]::IsPathRooted($ApkPath)) {
    $ApkPath
} else {
    Join-Path $RepoRoot $ApkPath
}

if (-not (Test-Path $ResolvedApkPath)) {
    throw "File APK tidak ditemukan: $ResolvedApkPath"
}

if ([string]::IsNullOrWhiteSpace($OutputDir)) {
    $OutputDir = Join-Path $env:USERPROFILE "Documents\WASANA-Releases"
}

# Temukan Android SDK build-tools terbaru untuk apksigner & aapt2
$SdkRoot = $env:ANDROID_HOME
if ([string]::IsNullOrWhiteSpace($SdkRoot)) { $SdkRoot = $env:ANDROID_SDK_ROOT }
if ([string]::IsNullOrWhiteSpace($SdkRoot)) {
    $SdkRoot = Join-Path $env:LOCALAPPDATA "Android\Sdk"
}

$BuildToolsRoot = Join-Path $SdkRoot "build-tools"
if (-not (Test-Path $BuildToolsRoot)) {
    throw "Android SDK build-tools tidak ditemukan di $BuildToolsRoot"
}

$LatestBuildTools = Get-ChildItem $BuildToolsRoot -Directory | Sort-Object Name -Descending | Select-Object -First 1
if ($null -eq $LatestBuildTools) {
    throw "Tidak ada versi build-tools di $BuildToolsRoot"
}

$Apksigner = Join-Path $LatestBuildTools.FullName "apksigner.bat"
$Aapt2 = Join-Path $LatestBuildTools.FullName "aapt2.exe"
if (-not (Test-Path $Apksigner) -or -not (Test-Path $Aapt2)) {
    throw "apksigner.bat atau aapt2.exe tidak ditemukan di $($LatestBuildTools.FullName)"
}

Write-Host "[1/6] Memverifikasi tanda tangan digital APK via apksigner..."
$PrevErrorAction = $ErrorActionPreference
$ErrorActionPreference = "Continue"
try {
    $VerifyOutput = (& $Apksigner verify --print-certs --verbose $ResolvedApkPath 2>&1) | ForEach-Object { $_.ToString() }
    $VerifyExitCode = $LASTEXITCODE
} finally {
    $ErrorActionPreference = $PrevErrorAction
}
if ($VerifyExitCode -ne 0) {
    throw "Verifikasi tanda tangan APK gagal:`n$($VerifyOutput -join "`n")"
}

$ShaMatch = $VerifyOutput | Select-String -Pattern "Signer #1 certificate SHA-256 digest:\s*([0-9a-fA-F:]+)"
if ($null -eq $ShaMatch) {
    throw "Tidak dapat membaca SHA-256 digest sertifikat APK dari apksigner."
}

$ActualSignerSha256 = $ShaMatch.Matches[0].Groups[1].Value.Replace(":", "").ToLowerInvariant()
if ($ActualSignerSha256 -ne $ExpectedSigningSha256) {
    throw "SHA-256 sertifikat penandatangan tidak cocok dengan kunci rilis resmi WASANA!`nExpected: $ExpectedSigningSha256`nActual:   $ActualSignerSha256"
}
Write-Host "      Sertifikat rilis terverifikasi ($ActualSignerSha256)."

Write-Host "[2/6] Mengekstrak metadata APK via aapt2..."
$PrevErrorAction = $ErrorActionPreference
$ErrorActionPreference = "Continue"
try {
    $BadgingOutput = (& $Aapt2 dump badging $ResolvedApkPath 2>&1) | ForEach-Object { $_.ToString() }
    $BadgingExitCode = $LASTEXITCODE
} finally {
    $ErrorActionPreference = $PrevErrorAction
}
if ($BadgingExitCode -ne 0) {
    throw "aapt2 dump badging gagal:`n$($BadgingOutput -join "`n")"
}

$PackageLine = ($BadgingOutput | Select-String -Pattern "^package:\s+name='([^']+)'\s+versionCode='(\d+)'\s+versionName='([^']+)'")
if ($null -eq $PackageLine) {
    throw "Metadata package/versionCode/versionName tidak ditemukan di output aapt2."
}

$PackageName = $PackageLine.Matches[0].Groups[1].Value
$VersionCode = [int]$PackageLine.Matches[0].Groups[2].Value
$VersionName = $PackageLine.Matches[0].Groups[3].Value

if ($PackageName -ne $ExpectedPackageName) {
    throw "Package name tidak cocok. Expected '$ExpectedPackageName', actual '$PackageName'."
}
if ($VersionCode -le 0) {
    throw "versionCode tidak valid: $VersionCode"
}
if ($MinimumSupportedVersionCode -lt 1 -or $MinimumSupportedVersionCode -gt $VersionCode) {
    throw "MinimumSupportedVersionCode harus antara 1 dan $VersionCode."
}
Write-Host "      Package: $PackageName | versionName: $VersionName | versionCode: $VersionCode"

$WebsiteVersionPath = Join-Path $RepoRoot "distribution\website\version.json"
if ((Test-Path $WebsiteVersionPath) -and (-not $AllowSameVersion)) {
    $ExistingManifest = Get-Content $WebsiteVersionPath -Raw | ConvertFrom-Json
    if ($null -ne $ExistingManifest.version_code) {
        $PrevCode = [int]$ExistingManifest.version_code
        if ($VersionCode -lt $PrevCode) {
            throw "version_code ($VersionCode) lebih kecil dari version_code sebelumnya ($PrevCode)."
        }
    }
}

Write-Host "[3/6] Menghitung checksum SHA-256 dan ukuran berkas APK..."
$ApkHash = (Get-FileHash -Path $ResolvedApkPath -Algorithm SHA256).Hash.ToLowerInvariant()
$ApkSizeBytes = [int64](Get-Item $ResolvedApkPath).Length
if ($ApkSizeBytes -le 0) {
    throw "Ukuran berkas APK tidak valid ($ApkSizeBytes byte)."
}

Write-Host "[4/6] Menyalin APK bertanda versi ke direktori staging luar repo..."
New-Item -ItemType Directory -Path $OutputDir -Force | Out-Null
$VersionedFileName = "wasana-$VersionName-$VersionCode.apk"
$StagedApkPath = Join-Path $OutputDir $VersionedFileName
Copy-Item -Path $ResolvedApkPath -Destination $StagedApkPath -Force

# Validasi salinan APK
$StagedHash = (Get-FileHash -Path $StagedApkPath -Algorithm SHA256).Hash.ToLowerInvariant()
if ($StagedHash -ne $ApkHash) {
    throw "Checksum salinan APK tidak cocok!"
}

Write-Host "[5/6] Membuat manifest version.json..."
$JakartaZone = [System.TimeZoneInfo]::FindSystemTimeZoneById("SE Asia Standard Time")
$JakartaNow = [System.TimeZoneInfo]::ConvertTimeFromUtc([System.DateTime]::UtcNow, $JakartaZone)
$ReleasedAtIso = $JakartaNow.ToString("yyyy-MM-ddTHH:mm:ss+07:00")

$CleanNotes = @($ReleaseNotes | Where-Object { -not [string]::IsNullOrWhiteSpace($_) } | ForEach-Object { $_.Trim() })
if ($CleanNotes.Count -eq 0) {
    throw "ReleaseNotes wajib berisi minimal satu item."
}

$ManifestObject = [ordered]@{
    schema_version                 = 1
    app_name                       = "WASANA"
    platform                       = "android"
    package_name                   = $ExpectedPackageName
    version_name                   = $VersionName
    version_code                   = $VersionCode
    minimum_supported_version_code = $MinimumSupportedVersionCode
    mandatory_update               = [bool]$MandatoryUpdate
    apk_url                        = "https://wasana.web.id/download/releases/$VersionedFileName"
    release_page_url               = "https://wasana.web.id/download/"
    sha256                         = $ApkHash
    size_bytes                     = $ApkSizeBytes
    released_at                    = $ReleasedAtIso
    release_notes                  = $CleanNotes
}

$ManifestJson = ($ManifestObject | ConvertTo-Json -Depth 4) + "`n"
$StagedManifestPath = Join-Path $OutputDir "version.json"
$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText($StagedManifestPath, $ManifestJson, $Utf8NoBom)

$ChecksumFilePath = Join-Path $OutputDir "$VersionedFileName.sha256.txt"
[System.IO.File]::WriteAllText($ChecksumFilePath, "$ApkHash  $VersionedFileName`n", $Utf8NoBom)

if ($SyncWebsiteManifest) {
    Write-Host "[6/6] Menyinkronkan metadata manifest ke distribution/website/version.json..."
    [System.IO.File]::WriteAllText($WebsiteVersionPath, $ManifestJson, $Utf8NoBom)
} else {
    Write-Host "[6/6] Selesai staging ke $OutputDir."
}

Write-Host ""
Write-Host "=== DIRECT APK RELEASE READY ==="
Write-Host "Staged APK   : $StagedApkPath"
Write-Host "Manifest     : $StagedManifestPath"
Write-Host "SHA-256      : $ApkHash"
Write-Host "Size (bytes) : $ApkSizeBytes"
Write-Host "Target URL   : $($ManifestObject.apk_url)"
Write-Host "Next step    : Upload $VersionedFileName ke /public_html/wasana.web.id/download/releases/, lalu upload version.json ke /public_html/wasana.web.id/download/version.json"
