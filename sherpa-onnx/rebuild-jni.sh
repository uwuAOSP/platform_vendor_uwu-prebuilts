#!/bin/bash
#
# SPDX-FileCopyrightText: The uwuAOSP Project
# SPDX-License-Identifier: Apache-2.0
#
set -euo pipefail

: "${ANDROID_NDK:?Set ANDROID_NDK to the NDK r27d directory}"
export SHERPA_ONNXRUNTIME_LIB_DIR="$(realpath "$(dirname "$0")/../onnxruntime/jni/arm64-v8a")"
work="$(realpath -m "${1:?Specify an empty work directory}")"
src="$(realpath "${2:?Specify the upstream v2.0.4 source tarball}")"
ort="$(realpath "${3:?Specify the ONNX Runtime Android 1.22.0 AAR}")"
printf '%s  %s\n' \
    f3688e5c97c6f2bf8cfd2bcfb4740005373a281054663162c52b026eebca2de1 "$src" \
    04a4617a9c797cf49225595e45b5546081cb34c86ac817581141577d3b7dbfe2 "$ort" | sha256sum -c -
unzip -p "$ort" jni/arm64-v8a/libonnxruntime.so | cmp - "$SHERPA_ONNXRUNTIME_LIB_DIR/libonnxruntime.so"
mkdir -p "$work"
cd "$work"
[[ -z "$(ls -A)" ]] || { echo "Use an empty work directory" >&2; exit 1; }
tar -xzf "$src"
unzip -q "$ort" 'headers/*'
export SHERPA_ONNXRUNTIME_INCLUDE_DIR="$work/headers"
cmake -S sherpa-onnx-2.0.4 -B arm64 -G Ninja \
  -DCMAKE_BUILD_TYPE=Release -DCMAKE_TOOLCHAIN_FILE="$ANDROID_NDK/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI=arm64-v8a -DANDROID_PLATFORM=android-29 -DANDROID_SUPPORT_FLEXIBLE_PAGE_SIZES=ON \
  -DCMAKE_SHARED_LINKER_FLAGS="-Wl,-z,max-page-size=16384 -Wl,--gc-sections" \
  -DANDROID_STL=c++_static -DBUILD_SHARED_LIBS=ON -DCMAKE_POLICY_VERSION_MINIMUM=3.10 \
  -DSHERPA_ONNX_ENABLE_PYTHON=OFF -DSHERPA_ONNX_ENABLE_TESTS=OFF -DSHERPA_ONNX_ENABLE_CHECK=OFF \
  -DSHERPA_ONNX_ENABLE_PORTAUDIO=OFF -DSHERPA_ONNX_ENABLE_JNI=ON -DSHERPA_ONNX_ENABLE_C_API=OFF \
  -DSHERPA_ONNX_ENABLE_BINARY=OFF -DSHERPA_ONNX_ENABLE_WEBSOCKET=OFF \
  -DSHERPA_ONNX_ENABLE_TTS=OFF -DSHERPA_ONNX_ENABLE_SPEAKER_DIARIZATION=OFF \
  -DSHERPA_ONNX_USE_PRE_INSTALLED_ONNXRUNTIME_IF_AVAILABLE=ON
cmake --build arm64 --target sherpa-onnx-jni -j8
jni=libsherpa-onnx-jni.so
"$ANDROID_NDK/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip" --strip-unneeded -o "$jni" "$(find arm64 -name "$jni" -type f -print -quit)"
readelf -d "$jni" | grep 'NEEDED'
readelf -W --dyn-syms "$jni" | grep 'OrtGetApiBase@VERS_1.22.0'
readelf -lW "$jni" | grep 'LOAD'
sha256sum "$jni"
