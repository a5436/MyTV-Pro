#!/usr/bin/env bash
# Debug/testing only, not an upstream-signed or production release APK.
set -euo pipefail
BASE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="${1:-$BASE/mytv-smart-source}"
[[ -f "$SOURCE/gradlew" ]] || { echo "Run prepare-source.sh first." >&2; exit 1; }
command -v java >/dev/null
command -v keytool >/dev/null
if [[ -z "${ANDROID_HOME:-}" ]]; then
    if [[ -d "${ANDROID_SDK_ROOT:-/nonexistent}" ]]; then export ANDROID_HOME="$ANDROID_SDK_ROOT"
    elif [[ -d "$HOME/Library/Android/sdk" ]]; then export ANDROID_HOME="$HOME/Library/Android/sdk"
    elif [[ -d "$HOME/Android/Sdk" ]]; then export ANDROID_HOME="$HOME/Android/Sdk"
    else echo "Android SDK not found; install SDK and set ANDROID_HOME." >&2; exit 1
    fi
fi
if [[ ! -d "$ANDROID_HOME/platforms/android-37" ]]; then
    echo "Pinned upstream requires Android SDK platform 37. Install it in Android Studio SDK Manager." >&2
    exit 1
fi
# Upstream uses its release signing config even for debug. Use the locally owned debug key.
mkdir -p "$HOME/.android"
export KEYSTORE="$HOME/.android/debug.keystore"
export KEYSTORE_PASSWORD=android KEY_ALIAS=androiddebugkey KEY_PASSWORD=android
if [[ ! -f "$KEYSTORE" ]]; then
    keytool -genkeypair -noprompt -keystore "$KEYSTORE" -storepass:env KEYSTORE_PASSWORD \
        -keypass:env KEY_PASSWORD -alias "$KEY_ALIAS" -dname "CN=Android Debug,O=Android,C=US" \
        -keyalg RSA -keysize 2048 -validity 10000 -storetype JKS
fi
cd "$SOURCE"
bash ./gradlew :core:data:testDebugUnitTest :tv:assembleOriginalDebug --stacktrace
find tv/build/outputs/apk/original/debug -type f -name '*.apk' -print
