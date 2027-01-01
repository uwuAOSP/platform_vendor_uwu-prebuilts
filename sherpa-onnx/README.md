<!--
SPDX-FileCopyrightText: The uwuAOSP Project
SPDX-License-Identifier: Apache-2.0
-->

# sherpa-onnx for Android

Link `sherpa-onnx-android` as a static Java dependency. Package
`libsherpa-onnx-jni` and `libonnxruntime` together with the app. This arm64
build targets API 29, supports 16 KiB pages and dynamically links the
[shared ONNX Runtime](../onnxruntime). Speech synthesis is disabled.
Keep the Java classes and fields accessed by JNI when optimizing an app.

## Sources and checksums

* [Upstream v2.0.4 AAR](https://github.com/k2-fsa/sherpa-onnx/releases/download/v2.0.4/sherpa-onnx-static-link-onnxruntime-2.0.4.aar)
  SHA-256 `0a8a733aeec4da28f0a22375606ee1c7d8b9c7125babd707a9a0d4e3a3975087`.
  Extract only `classes.jar`, SHA-256
  `9a265f3a7f9e3c28aaa2f7922f4725d33b4b0b7e72f565851b841e0333dfd4b3`.
* [sherpa-onnx source](https://codeload.github.com/k2-fsa/sherpa-onnx/tar.gz/refs/tags/v2.0.4)
  SHA-256 `f3688e5c97c6f2bf8cfd2bcfb4740005373a281054663162c52b026eebca2de1`.
  The unmodified tree and its CMake dependencies supply the JNI build.
* [ONNX Runtime Android 1.22.0 headers](https://repo.maven.apache.org/maven2/com/microsoft/onnxruntime/onnxruntime-android/1.22.0/onnxruntime-android-1.22.0.aar)
  SHA-256 `04a4617a9c797cf49225595e45b5546081cb34c86ac817581141577d3b7dbfe2`.
  The bundled arm64 runtime must match the shared binary byte for byte.

## Rebuilding JNI

Use Linux x86_64 with CMake, Ninja and NDK r27d. Set `ANDROID_NDK` to the
NDK directory, download the two source inputs outside the Android tree
and run the following from this directory. The script verifies the inputs,
builds in the specified scratch directory and prints the resulting digest.
Review the file before copying it into `jni/arm64-v8a/`. Standard Android
builds use the checked-in files and need no network access.

```bash
bash rebuild-jni.sh /tmp/sherpa-build /tmp/sherpa.tar.gz /tmp/ort.aar
```
