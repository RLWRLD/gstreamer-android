LOCAL_PATH := $(call my-dir)

# GStreamer links statically into libgstreamer_android.so with only these plugins.
GSTREAMER_ROOT := $(GSTREAMER_ROOT_ANDROID)/arm64
GSTREAMER_NDK_BUILD_PATH := $(GSTREAMER_ROOT)/share/gst-android/ndk-build/
include $(GSTREAMER_NDK_BUILD_PATH)/plugins.mk
GSTREAMER_PLUGINS := coreelements app rtp rtpmanager srtp dtls nice sctp webrtc
GSTREAMER_EXTRA_DEPS := gstreamer-app-1.0 gstreamer-rtp-1.0 gstreamer-sdp-1.0 gstreamer-webrtc-1.0 \
	libsoup-3.0 json-glib-1.0
GSTREAMER_INCLUDE_FONTS := no
GSTREAMER_INCLUDE_CA_CERTIFICATES := no
include $(GSTREAMER_NDK_BUILD_PATH)/gstreamer-1.0.mk
