#!/usr/bin/env bash
# Makes the debug signing key for the test APK of the phone, if there is none yet.
#
# Why a script: the test APK must be signed with ONE key every time, or Android refuses to install a
# new build over the old one. And the key must look old: Android phones whose clock is a bit behind
# reject a certificate that "starts in the future" and say "the package is invalid". So the key
# starts in 2020, not now. It is a debug key, the same as the one Android Studio makes: it signs
# only the test APK, never a release.
#
# Used by the CI jobs `debug-key` and `phone-apk` (.github/workflows/dart.yml).
set -euo pipefail

store="$HOME/.android/debug.keystore"

if [ -s "$store" ]; then
  echo "The debug key is already there."
  exit 0
fi

mkdir -p "$HOME/.android"
keytool -genkeypair \
  -keystore "$store" \
  -storepass android -keypass android \
  -alias androiddebugkey \
  -keyalg RSA -keysize 2048 \
  -startdate "2020/01/01 00:00:00" -validity 14000 \
  -dname "CN=Android Debug,O=Android,C=US"
echo "Made a new debug key."
