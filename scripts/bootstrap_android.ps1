$ErrorActionPreference = 'Stop'
$Root = Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)
$Temp = Join-Path ([System.IO.Path]::GetTempPath()) ("lexitra_android_" + [guid]::NewGuid().ToString('N'))
$Scaffold = Join-Path $Temp 'scaffold'
$IconBackup = Join-Path $Temp 'icons'
New-Item -ItemType Directory -Force -Path $Scaffold | Out-Null

if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
  throw 'Flutter is not installed or not on PATH. Install Flutter 3.50.1+ first.'
}

New-Item -ItemType Directory -Force -Path $IconBackup | Out-Null
$Densities = @('mipmap-mdpi', 'mipmap-hdpi', 'mipmap-xhdpi', 'mipmap-xxhdpi', 'mipmap-xxxhdpi')
foreach ($Density in $Densities) {
  $Source = Join-Path $Root "android/app/src/main/res/$Density/ic_launcher.png"
  if (Test-Path $Source) { Copy-Item $Source (Join-Path $IconBackup "$Density.png") }
}

flutter create --no-pub --platforms=android --org com.lexitra --project-name wordadventure $Scaffold
if ($LASTEXITCODE -ne 0) { throw 'Flutter could not generate the Android scaffold.' }

$Android = Join-Path $Root 'android'
if (Test-Path $Android) { Remove-Item -Recurse -Force $Android }
Copy-Item -Recurse (Join-Path $Scaffold 'android') $Android

$Manifest = Join-Path $Android 'app/src/main/AndroidManifest.xml'
if (Test-Path $Manifest) {
  $Text = Get-Content $Manifest -Raw
  $Text = $Text.Replace('android:label="wordadventure"', 'android:label="LEXITRA"')
  Set-Content -Path $Manifest -Value $Text -Encoding UTF8
}

foreach ($Density in $Densities) {
  $Icon = Join-Path $IconBackup "$Density.png"
  if (Test-Path $Icon) {
    $Destination = Join-Path $Android "app/src/main/res/$Density"
    New-Item -ItemType Directory -Force -Path $Destination | Out-Null
    Copy-Item $Icon (Join-Path $Destination 'ic_launcher.png') -Force
  }
}

if (-not (Test-Path (Join-Path $Android 'gradle/wrapper/gradle-wrapper.jar'))) {
  throw 'Flutter did not generate the Gradle wrapper JAR. Check your Flutter installation.'
}

Remove-Item -Recurse -Force $Temp
Write-Host 'Android scaffold and Gradle wrapper generated. Next run: flutter pub get; flutter analyze; flutter test'
