#!/usr/bin/env bash
set -euo pipefail
target=${1:?target}
here="$(cd "$(dirname "$0")" && pwd)"
out="$PWD/artifacts/$target"
mkdir -p "$out"
rev=4762ad7316dcdec20016ab5985fb46a27902204d
dir="$RUNNER_TEMP/llama"
if [[ ! -e "$dir/llama.h" && ! -e "$dir/include/llama.h" ]]; then
  mkdir -p "$dir"
  curl -fsSL --retry 3 "https://codeload.github.com/ggml-org/llama.cpp/tar.gz/$rev" | tar -xz -C "$dir" --strip-components=1
fi
b="$RUNNER_TEMP/build-$target"
args=(-S "$here" -B "$b" -DLLAMA_SRC="$dir" -G Ninja)
if [[ $target != linux ]]; then
  ndk="${ANDROID_NDK_LATEST_HOME:-$ANDROID_NDK_HOME}"
  args+=(-DCMAKE_TOOLCHAIN_FILE="$ndk/build/cmake/android.toolchain.cmake" -DANDROID_ABI="$target" -DANDROID_PLATFORM=android-24 -DANDROID_STL=c++_static)
fi
cmake "${args[@]}"
cmake --build "$b" --target khutwa --parallel 3
if [[ $target == linux ]]; then
  model="$RUNNER_TEMP/Qwen3-0.6B-Q4_K_M.gguf"
  curl --max-time 200 -fsSL --retry 2 -o "$model" "https://huggingface.co/unsloth/Qwen3-0.6B-GGUF/resolve/main/Qwen3-0.6B-Q4_K_M.gguf?download=true"
  echo "ac2d97712095a558e31573f62f466a3f9d93990898b0ec79d7c974c1780d524a  $model" | sha256sum -c -
  stat --format=%s "$model"
  "$b/khutwa" "$model" | tee "$out/inference.txt"
else
  tools="$ndk/toolchains/llvm/prebuilt/linux-x86_64/bin"
  "$tools/llvm-strip" "$b/libkhutwa.so" -o "$out/libkhutwa.so"
  "$tools/llvm-nm" -D --defined-only "$out/libkhutwa.so" | grep Java_de_khutwa_studio_LocalTutor_infer
  "$tools/llvm-readelf" -d "$out/libkhutwa.so" | grep NEEDED
  cp "$dir/LICENSE" "$out/llama-license.txt"
  sha256sum "$out/libkhutwa.so"
fi
