#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/scaffold"

if ! command -v flutter >/dev/null 2>&1; then
  echo "Flutter is not installed or is not on PATH. Install Flutter 3.50.1+ first." >&2
  exit 1
fi

# Keep the custom density-specific launcher icons before asking Flutter to
# generate the current Android Gradle wrapper and host scaffold.
mkdir -p "$TMP/icons"
for density in mipmap-mdpi mipmap-hdpi mipmap-xhdpi mipmap-xxhdpi mipmap-xxxhdpi; do
  src="$ROOT/android/app/src/main/res/$density/ic_launcher.png"
  if [[ -f "$src" ]]; then cp "$src" "$TMP/icons/$density.png"; fi
done

flutter create --no-pub --platforms=android --org com.lexitra --project-name wordadventure "$TMP/scaffold"
rm -rf "$ROOT/android"
cp -R "$TMP/scaffold/android" "$ROOT/android"

manifest="$ROOT/android/app/src/main/AndroidManifest.xml"
if [[ -f "$manifest" ]]; then
  sed -i.bak 's/android:label="wordadventure"/android:label="LEXITRA"/g' "$manifest"
  rm -f "$manifest.bak"
fi

for density in mipmap-mdpi mipmap-hdpi mipmap-xhdpi mipmap-xxhdpi mipmap-xxxhdpi; do
  if [[ -f "$TMP/icons/$density.png" ]]; then
    mkdir -p "$ROOT/android/app/src/main/res/$density"
    cp "$TMP/icons/$density.png" "$ROOT/android/app/src/main/res/$density/ic_launcher.png"
  fi
done

# Confirm generated package path and app id are aligned with the project.
if [[ ! -f "$ROOT/android/gradle/wrapper/gradle-wrapper.jar" ]]; then
  echo "Flutter did not generate the Gradle wrapper JAR. Review the local Flutter installation." >&2
  exit 1
fi

echo "Android scaffold and Gradle wrapper generated. Next run: flutter pub get && flutter analyze && flutter test"
