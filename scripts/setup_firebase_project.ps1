# ==============================================================================
# Universal One-Click Firebase Setup Script for Flutter Apps
# ==============================================================================
# Usage Example:
# powershell -ExecutionPolicy Bypass -File scripts/setup_firebase_project.ps1 `
#   -ProjectId "pyromagma" `
#   -ProjectNumber "545299117" `
#   -AppName "pyromagma" `
#   -PackageName "com.pyromagma.pyro_magma" `
#   -BundleId "com.pyromagma.pyroMagma" `
#   -SupportEmail "oakgeol@gmail.com" `
#   -EnableGoogleAuth $true `
#   -EnableAnonymousAuth $true `
#   -EnableEmailAuth $true
# ==============================================================================

param(
    [string]$ProjectId = "pyromagma",
    [string]$ProjectNumber = "545299117",
    [string]$AppName = "pyromagma",
    [string]$PackageName = "com.pyromagma.pyro_magma",
    [string]$BundleId = "com.pyromagma.pyroMagma",
    [string]$SupportEmail = "oakgeol@gmail.com",

    # ==========================================================================
    # 🎛️ MODULE TOGGLES (Set $false or comment out in call to disable)
    # ==========================================================================
    [bool]$EnableAndroid = $true,
    [bool]$EnableIOS = $true,
    [bool]$EnableWebWindows = $true,

    [bool]$EnableGoogleAuth = $true,
    [bool]$EnableAnonymousAuth = $true,
    [bool]$EnableEmailAuth = $true,

    [bool]$DeployAuthRules = $true
)

$ErrorActionPreference = "Stop"

# Detect target directories automatically
$androidAppDir = "android/app"
if (-not (Test-Path "android") -and (Test-Path "pyro_magma/android")) {
    $androidAppDir = "pyro_magma/android/app"
}

$iosRunnerDir = "ios/Runner"
if (-not (Test-Path "ios") -and (Test-Path "pyro_magma/ios")) {
    $iosRunnerDir = "pyro_magma/ios/Runner"
}

$libDir = "lib"
if (-not (Test-Path "lib") -and (Test-Path "pyro_magma/lib")) {
    $libDir = "pyro_magma/lib"
}

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "🔥 Universal Firebase One-Click Configurator" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host " Target Project ID: $ProjectId ($ProjectNumber)" -ForegroundColor Yellow
Write-Host " Target Directory:  $PWD" -ForegroundColor Yellow
Write-Host " App Directories:   Android -> $androidAppDir, iOS -> $iosRunnerDir, Lib -> $libDir" -ForegroundColor Yellow
Write-Host "============================================================" -ForegroundColor Cyan

# 1. Environment PATH Setup
$env:PATH = "D:\VSCode-win32-x64-1.88.0\node-v24.16.0-win-x64;D:\VSCode-win32-x64-1.88.0\flutter_windows_3.47.1-stable\flutter\bin;C:\Users\Ngokel\AppData\Roaming\npm;C:\Users\Ngokel\AppData\Local\Pub\Cache\bin;" + $env:PATH

Write-Host "🚀 [1/6] Verifying Firebase CLI login status..." -ForegroundColor Green
$projectsRaw = npx.cmd -y firebase-tools@latest projects:list | Out-String
if ($projectsRaw -notmatch "Project ID|Preparing the list|project") {
    Write-Error "Firebase CLI is not logged in or failed to list projects. Run 'firebase login' first."
    exit 1
}

# 2. Register Apps on Firebase
Write-Host "📱 [2/6] Registering / Verifying Apps on Firebase project '$ProjectId'..." -ForegroundColor Green

# Fetch Apps List in JSON
$appsListRaw = npx.cmd -y firebase-tools@latest apps:list --project $ProjectId --json | Out-String
$appsJsonStart = $appsListRaw.IndexOf('{')
$appsJsonEnd = $appsListRaw.LastIndexOf('}')
$appsObj = $appsListRaw.Substring($appsJsonStart, $appsJsonEnd - $appsJsonStart + 1) | ConvertFrom-Json

$androidApp = $appsObj.result | Where-Object { $_.platform -eq "ANDROID" }
$iosApp = $appsObj.result | Where-Object { $_.platform -eq "IOS" }
$webApp = $appsObj.result | Where-Object { $_.platform -eq "WEB" }

# Register Android if enabled and missing
if ($EnableAndroid -and -not $androidApp) {
    Write-Host "  Creating ANDROID App..." -ForegroundColor Yellow
    npx.cmd -y firebase-tools@latest apps:create ANDROID "${AppName}_android" --package-name "$PackageName" --project $ProjectId
}

# Register iOS if enabled and missing
if ($EnableIOS -and -not $iosApp) {
    Write-Host "  Creating IOS App..." -ForegroundColor Yellow
    npx.cmd -y firebase-tools@latest apps:create IOS "${AppName}_ios" --bundle-id "$BundleId" --project $ProjectId
}

# Register Web/Windows if enabled and missing
if ($EnableWebWindows -and -not $webApp) {
    Write-Host "  Creating WEB App..." -ForegroundColor Yellow
    npx.cmd -y firebase-tools@latest apps:create WEB "${AppName}_web" --project $ProjectId
}

# Re-fetch Apps List
$appsListRaw = npx.cmd -y firebase-tools@latest apps:list --project $ProjectId --json | Out-String
$appsJsonStart = $appsListRaw.IndexOf('{')
$appsJsonEnd = $appsListRaw.LastIndexOf('}')
$appsObj = $appsListRaw.Substring($appsJsonStart, $appsJsonEnd - $appsJsonStart + 1) | ConvertFrom-Json

$androidAppId = ($appsObj.result | Where-Object { $_.platform -eq "ANDROID" }).appId
$iosAppId = ($appsObj.result | Where-Object { $_.platform -eq "IOS" }).appId
$webAppId = ($appsObj.result | Where-Object { $_.platform -eq "WEB" }).appId

Write-Host "  Android App ID: $androidAppId" -ForegroundColor Cyan
Write-Host "  iOS App ID:     $iosAppId" -ForegroundColor Cyan
Write-Host "  Web App ID:     $webAppId" -ForegroundColor Cyan

# 3. Download Config Files
Write-Host "📥 [3/6] Downloading SDK Config files..." -ForegroundColor Green

$androidApiKey = "NOT_CONFIGURED"
if ($EnableAndroid -and $androidAppId) {
    $googleServicesTarget = "$androidAppDir/google-services.json"
    if (Test-Path $googleServicesTarget) { Remove-Item $googleServicesTarget -Force }
    if (-not (Test-Path $androidAppDir)) { New-Item -ItemType Directory -Path $androidAppDir -Force }
    npx.cmd -y firebase-tools@latest apps:sdkconfig ANDROID $androidAppId --project $ProjectId --out $googleServicesTarget

    $androidJson = Get-Content -Path $googleServicesTarget -Raw | ConvertFrom-Json
    $androidApiKey = $androidJson.client[0].api_key[0].current_key
}

$iosApiKey = "NOT_CONFIGURED"
if ($EnableIOS -and $iosAppId) {
    $plistTarget = "$iosRunnerDir/GoogleService-Info.plist"
    if (Test-Path $plistTarget) { Remove-Item $plistTarget -Force }
    if (-not (Test-Path $iosRunnerDir)) { New-Item -ItemType Directory -Path $iosRunnerDir -Force }
    npx.cmd -y firebase-tools@latest apps:sdkconfig IOS $iosAppId --project $ProjectId --out $plistTarget

    $iosPlist = Get-Content -Path $plistTarget -Raw
    if ($iosPlist -match "<key>API_KEY</key>\s*<string>([^<]+)</string>") {
        $iosApiKey = $Matches[1]
    }
}

$webApiKey = "NOT_CONFIGURED"
$storageBucket = "$ProjectId.firebasestorage.app"
$measurementId = ""

if ($EnableWebWindows -and $webAppId) {
    $webSdkRaw = npx.cmd -y firebase-tools@latest apps:sdkconfig WEB $webAppId --project $ProjectId --json | Out-String
    $webJsonStart = $webSdkRaw.IndexOf('{')
    $webJsonEnd = $webSdkRaw.LastIndexOf('}')
    $webSdkObj = $webSdkRaw.Substring($webJsonStart, $webJsonEnd - $webJsonStart + 1) | ConvertFrom-Json
    $webConfig = $webSdkObj.result.sdkConfig

    $webApiKey = $webConfig.apiKey
    $webAppId = $webConfig.appId
    $measurementId = if ($webConfig.measurementId) { $webConfig.measurementId } else { "" }
}

# 4. Create / Update .firebaserc & firebase.json
Write-Host "⚙️ [4/6] Updating .firebaserc & firebase.json..." -ForegroundColor Green

$firebaserc = @"
{
  "projects": {
    "default": "$ProjectId"
  }
}
"@
Set-Content -Path ".firebaserc" -Value $firebaserc -Encoding UTF8

$firebaseJson = @"
{
  "projects": {
    "default": "$ProjectId"
  },
  "auth": {
    "providers": {
      "anonymous": $(if ($EnableAnonymousAuth) { "true" } else { "false" }),
      "emailPassword": $(if ($EnableEmailAuth) { "true" } else { "false" }),
      "googleSignIn": {
        "oAuthBrandDisplayName": "$AppName",
        "supportEmail": "$SupportEmail"
      }
    }
  }
}
"@
Set-Content -Path "firebase.json" -Value $firebaseJson -Encoding UTF8

# 5. Deploy Auth Rules
if ($DeployAuthRules) {
    Write-Host "🔒 [5/6] Deploying Firebase Auth providers..." -ForegroundColor Green
    npx.cmd -y firebase-tools@latest deploy --only auth --project $ProjectId
} else {
    Write-Host "🔒 [5/6] Deploy Auth Rules skipped (DeployAuthRules = `$false)." -ForegroundColor Yellow
}

# 6. Generate firebase_options.dart
$firebaseOptionsTarget = "$libDir/firebase_options.dart"
Write-Host "📝 [6/6] Generating $firebaseOptionsTarget..." -ForegroundColor Green

$firebaseOptionsCode = @"
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Default [FirebaseOptions] for use with your Firebase apps.
/// Automatically generated for Firebase Project: $ProjectId ($ProjectNumber).
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for linux.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: '$webApiKey',
    appId: '$webAppId',
    messagingSenderId: '$ProjectNumber',
    projectId: '$ProjectId',
    authDomain: '$ProjectId.firebaseapp.com',
    storageBucket: '$storageBucket',
    measurementId: '$measurementId',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: '$androidApiKey',
    appId: '$androidAppId',
    messagingSenderId: '$ProjectNumber',
    projectId: '$ProjectId',
    storageBucket: '$storageBucket',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: '$iosApiKey',
    appId: '$iosAppId',
    messagingSenderId: '$ProjectNumber',
    projectId: '$ProjectId',
    storageBucket: '$storageBucket',
    iosBundleId: '$BundleId',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: '$iosApiKey',
    appId: '$iosAppId',
    messagingSenderId: '$ProjectNumber',
    projectId: '$ProjectId',
    storageBucket: '$storageBucket',
    iosBundleId: '$BundleId',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: '$webApiKey',
    appId: '$webAppId',
    messagingSenderId: '$ProjectNumber',
    projectId: '$ProjectId',
    authDomain: '$ProjectId.firebaseapp.com',
    storageBucket: '$storageBucket',
    measurementId: '$measurementId',
  );
}
"@

Set-Content -Path $firebaseOptionsTarget -Value $firebaseOptionsCode -Encoding UTF8

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "🎉 Firebase One-Click Setup Completed for '$ProjectId'!" -ForegroundColor Green
Write-Host "============================================================" -ForegroundColor Cyan
