# GStreamer for Android arm64

This project selects and links plugins from the [GStreamer Android SDK](https://gstreamer.freedesktop.org/data/pkg/android/1.28.8/). GStreamer and its dependencies are upstream projects. See [third-party notices](THIRD_PARTY_NOTICES.txt) for authors and licenses.

Run `bash build.sh` on Linux with Android NDK 27.2.12479018 under `$ANDROID_HOME/ndk` (default SDK directory `~/Android/Sdk`), GNU tar, xz, curl, Perl, GNU Make, pkg-config and GNU coreutils. Downloads are cached under `~/Android/downloads` or `$DOWNLOADS` and checked against pinned SHA-256 digests.

The SDK ships with OpenSSL 3.5.0. This build compiles [OpenSSL 3.5.10](https://github.com/openssl/openssl/releases/tag/openssl-3.5.10) for Android API 33 and installs its static libraries in the extracted SDK before linking. The source archive includes the matching upstream tarball and updates the version and checksum in the Cerbero recipe.

The five files under `build/release/` belong to one release. Verify them together with `(cd build/release && sha256sum -c SHA256SUMS)`. Use a new release tag for any change to these files.

- `libgstreamer_android.so` contains the plugins listed in `jni/Android.mk`.
- `headers.tar.xz` supplies the public headers and arm64 GLib configuration for compiling clients.
- `THIRD_PARTY_NOTICES.txt` includes the shared Apache 2.0 text and Android startup notices.
- `sources.tar.xz` contains this build configuration, [upstream source archives](https://gstreamer.freedesktop.org/data/pkg/src/1.28.8/) for the linked components, and the [Cerbero recipes and patches](https://gitlab.freedesktop.org/gstreamer/cerbero/-/tree/1.28.8). The SCTP source is in gst-plugins-bad.
- `SHA256SUMS` covers all four artifacts.

To rebuild with modified libraries, extract `sources.tar.xz`, follow the included Cerbero build instructions with `config/cross-android-arm64.cbc`, and use the resulting arm64 SDK in place of the stock SDK. Run the NDK command from `build.sh` with `GSTREAMER_ROOT_ANDROID` pointing to the parent of that `arm64` directory. Preserve the original ABI and plugin set. The regular release build always extracts the pinned upstream SDK.
