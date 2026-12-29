#!/bin/bash
set -eu
BIN="$ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin"
for target in aarch64-linux-android x86_64-linux-android armv7-linux-androideabi; do
  case $target in
    aarch64*) abi=arm64-v8a ;;
    x86*) abi=x86_64 ;;
    armv7*) abi=armeabi-v7a ;;
  esac
  env "CARGO_TARGET_$(echo "$target" | tr a-z- A-Z_)_LINKER=$BIN/${target/armv7-/armv7a-}29-clang" \
    RUSTFLAGS="-C link-arg=-Wl,-z,max-page-size=16384" \
    cargo build --locked --manifest-path core/Cargo.toml --release --target "$target" -j 4
  mkdir -p "android/app/src/main/jniLibs/$abi"
  cp "core/target/$target/release/libgapix.so" "android/app/src/main/jniLibs/$abi/"
done
