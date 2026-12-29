#!/usr/bin/env bash
# What an Android phone downloads, and what the app takes on it, measured on a release
# build for arm64: rule 14 of docs/prompt/rules.md. For a cloud session (Linux).
#
#   bash tool/android_size.sh
#
# The key and the Firebase file it builds with are throwaway ones, in paths git ignores, and
# are removed afterwards. The APK it makes is not one to give to anybody.
set -euo pipefail

PROJECT="$(cd "$(dirname "$0")/.." && pwd)"
SDK="${ANDROID_HOME:-$HOME/android-sdk}"
TOOLS=13114758
PLATFORM=36
BUILD_TOOLS=36.0.0
GRADLE_INIT="${GRADLE_USER_HOME:-$HOME/.gradle}/init.d"

made=()
cleanup() { [ ${#made[@]} -eq 0 ] || rm -f "${made[@]}"; }
trap cleanup EXIT

manager="$SDK/cmdline-tools/latest/bin/sdkmanager"
if [ ! -x "$manager" ]; then
  echo "Installing the Android command line tools in $SDK"
  zip="$(mktemp -d)"
  curl -fsSL -o "$zip/tools.zip" "https://dl.google.com/android/repository/commandlinetools-linux-${TOOLS}_latest.zip"
  mkdir -p "$SDK/cmdline-tools"
  unzip -q "$zip/tools.zip" -d "$zip"
  rm -rf "$SDK/cmdline-tools/latest"
  mv "$zip/cmdline-tools" "$SDK/cmdline-tools/latest"
  rm -rf "$zip"
fi
# `yes` ends with an error once nobody reads it, which is not one here.
(yes || true) 2> /dev/null | "$manager" --sdk_root="$SDK" --licenses > /dev/null
"$manager" --sdk_root="$SDK" "platform-tools" "platforms;android-$PLATFORM" "build-tools;$BUILD_TOOLS" > /dev/null
export ANDROID_HOME="$SDK"

# A real key or Firebase file (the user's own computer) is used as it is and never touched.
if [ ! -f "$PROJECT/android/key.properties" ]; then
  key="$PROJECT/android/app/size-throwaway.jks"
  made+=("$key" "$PROJECT/android/key.properties")
  rm -f "$key"
  keytool -genkeypair -keystore "$key" -storepass throwaway -keypass throwaway -alias size \
    -keyalg RSA -keysize 2048 -validity 2 -dname "CN=Size" > /dev/null 2>&1
  printf 'storeFile=app/size-throwaway.jks\nstorePassword=throwaway\nkeyAlias=size\nkeyPassword=throwaway\n' \
    > "$PROJECT/android/key.properties"
fi
if [ ! -f "$PROJECT/android/app/google-services.json" ]; then
  made+=("$PROJECT/android/app/google-services.json")
  cat > "$PROJECT/android/app/google-services.json" <<'JSON'
{
  "project_info": {"project_number": "1", "project_id": "placeholder", "storage_bucket": "placeholder.appspot.com"},
  "client": [
    {
      "client_info": {"mobilesdk_app_id": "1:1:android:1", "android_client_info": {"package_name": "com.finance.cash_flow"}},
      "oauth_client": [],
      "api_key": [{"current_key": "placeholder"}],
      "services": {"appinvite_service": {"other_platform_oauth_client": []}}
    }
  ],
  "configuration_version": "1"
}
JSON
fi

# From a cloud session Maven Central answers "too many requests": Google's mirror of it does not.
mkdir -p "$GRADLE_INIT"
mirror="$GRADLE_INIT/cashflow-size-mirror.init.gradle"
made+=("$mirror")
cat > "$mirror" <<'GRADLE'
def mirror = new URI('https://maven-central.storage-download.googleapis.com/maven2')
def swap = { repositories ->
  repositories.withType(MavenArtifactRepository).configureEach { r ->
    if (r.url.host in ['repo.maven.apache.org', 'repo1.maven.org']) r.url = mirror
  }
}
beforeSettings { settings ->
  // Flutter's own Gradle build names no places, so only the plugin portal is asked, and it sends on to
  // Maven Central for all it does not have itself. The mirror and Google come before it.
  settings.pluginManagement.repositories {
    maven { url = mirror }
    google()
    gradlePluginPortal()
  }
  swap(settings.pluginManagement.repositories)
  swap(settings.buildscript.repositories)
  swap(settings.dependencyResolutionManagement.repositories)
}
allprojects {
  swap(buildscript.repositories)
  swap(repositories)
}
GRADLE

cd "$PROJECT"
flutter pub get > /dev/null
flutter build apk --release --target-platform android-arm64 --analyze-size

# The APK keeps its libraries uncompressed, so its own size is what a phone keeps, not what it downloads.
python3 -I - "$PROJECT/build/app/outputs/flutter-apk/app-release.apk" <<'PY'
import os, sys, zipfile, zlib

apk = sys.argv[1]
download, kept, parts = 0, os.path.getsize(apk), {}
with zipfile.ZipFile(apk) as z:
    for i in z.infolist():
        name = i.filename.split('/')
        # Libraries of plugins for other processors: Google Play does not send them to an arm64 phone.
        if name[0] == 'lib' and name[1] != 'arm64-v8a':
            kept -= i.compress_size
            continue
        size = i.compress_size
        if i.compress_type == zipfile.ZIP_STORED:
            size = min(size, len(zlib.compress(z.read(i), 9)))
        download += size
        part = name[-1] if name[0] == 'lib' else name[0] if len(name) > 1 else i.filename
        parts[part] = parts.get(part, 0) + size

mb = lambda n: f'{n / 1e6:.2f} MB'
print()
for part, size in sorted(parts.items(), key=lambda p: -p[1])[:8]:
    print(f'  {part:<28}{mb(size):>10}' + ('   the code of the app' if part == 'libapp.so' else ''))
print()
print(f'A phone downloads about {mb(download)} ({download:,} bytes)')
print(f'The app takes about     {mb(kept)} on the phone')
PY
