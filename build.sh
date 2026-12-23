#!/usr/bin/env bash
# Build the arm64 GStreamer release with the Android NDK and upstream SDK.
set -euo pipefail
umask 022
cd "$(dirname "$0")"

NDK="${ANDROID_HOME:-$HOME/Android/Sdk}/ndk/27.2.12479018"
VERSION=1.28.8
DOWNLOADS="${DOWNLOADS:-$HOME/Android/downloads}"
OUT="$PWD/build"
RELEASE="$OUT/release"
mkdir -p "$RELEASE" "$DOWNLOADS"

fetch() {
  local file="$DOWNLOADS/$1" url="$2/$1"
  if [[ ! -f "$file" ]]; then
    curl -fLsS "$url" -o "$file.part"
    mv "$file.part" "$file"
  fi
  echo "$3  $file" | sha256sum --check
}

pkg=https://gstreamer.freedesktop.org/data/pkg
sdk="gstreamer-1.0-android-universal-$VERSION.tar.xz"
fetch "$sdk" "$pkg/android/$VERSION" f19c6f971a956675402452fce0fe772d66dbd0d28d70999618355813ea593a99
tar -xJf "$DOWNLOADS/$sdk" -C "$OUT" arm64

"$NDK/ndk-build" NDK_PROJECT_PATH=. APP_BUILD_SCRIPT=jni/Android.mk \
  NDK_APPLICATION_MK=jni/Application.mk NDK_OUT="$OUT/obj" NDK_LIBS_OUT="$OUT/lib" \
  GSTREAMER_ROOT_ANDROID="$OUT" GSTREAMER_BUILD_DIR="$OUT/gst-android-build" \
  GSTREAMER_JAVA_SRC_DIR="$OUT/gstreamer-java" GSTREAMER_ASSETS_DIR="$OUT/gstreamer-assets"

cp "$OUT/lib/arm64-v8a/libgstreamer_android.so" THIRD_PARTY_NOTICES.txt "$RELEASE/"
archive=(tar --sort=name --mtime=@0 --owner=0 --group=0 --numeric-owner -cJf)
"${archive[@]}" "$RELEASE/headers.tar.xz" \
  -C "$OUT/arm64" include/{gstreamer-1.0,glib-2.0,libsoup-3.0,json-glib-1.0} lib/glib-2.0/include

sources="cerbero-$VERSION.tar.xz"
fetch "$sources" "$pkg/src/$VERSION" 81cf10e536d3829bd6993efc3d0cd08ddcda9383d5eb30db5b772a6505589382
# The upstream source package contains dependency archives but omits the recipes and patches.
recipes="cerbero-$VERSION.tar.gz"
fetch "$recipes" "https://gitlab.freedesktop.org/gstreamer/cerbero/-/archive/$VERSION" \
  50361646dbab5c2ccd3ff5a4135fe1aab78ebb8d0f00c21b778cd46ab8faaf34
# Keep files left by previous builds out of the source distribution.
stage=$(mktemp -d "$OUT/sources.XXXXXX")
tar -xzf "$DOWNLOADS/$recipes" -C "$stage"
tar -xJf "$DOWNLOADS/$sources" -C "$stage" --wildcards \
  "cerbero-$VERSION/sources/"{gstreamer-1.0,gst-plugins-base-1.0,gst-plugins-good-1.0,gst-plugins-bad-1.0}"-$VERSION/" \
  "cerbero-$VERSION/sources/"{glib,json-glib,libsoup,libnice,libiconv,proxy-libintl,orc,openssl,pcre2,libffi,libsrtp,nghttp2,libpsl,sqlite3,zlib}"-[0-9]*/"
XZ_OPT=-1 "${archive[@]}" "$RELEASE/sources.tar.xz" build.sh jni/Android.mk jni/Application.mk \
  THIRD_PARTY_NOTICES.txt README.md -C "$stage" "cerbero-$VERSION"
cd "$RELEASE"
sha256sum libgstreamer_android.so headers.tar.xz THIRD_PARTY_NOTICES.txt sources.tar.xz > SHA256SUMS
