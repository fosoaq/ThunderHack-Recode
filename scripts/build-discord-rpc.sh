#!/bin/sh
# Rebuilds src/main/resources/darwin/libdiscord-rpc.dylib as a universal (arm64 + x86_64) binary.
# Needs macOS with the Xcode command line tools.
set -eu

out="$(cd "$(dirname "$0")/.." && pwd)/src/main/resources/darwin/libdiscord-rpc.dylib"
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT

git clone -q https://github.com/discord/discord-rpc.git "$work/rpc"
git -C "$work/rpc" checkout -q 963aa9f3e5ce81a4682c6ca3d136cddda614db33
git clone -q --depth 1 --branch v1.1.0 https://github.com/Tencent/rapidjson.git "$work/rapidjson"

cd "$work/rpc/src"
flags="-arch arm64 -arch x86_64 -mmacosx-version-min=11.0 -O2 -I../include -DDISCORD_OSX -DDISCORD_DYNAMIC_LIB -DDISCORD_BUILDING_SDK"
for f in discord_rpc.cpp rpc_connection.cpp serialization.cpp connection_unix.cpp; do
    clang++ $flags -std=c++14 -I"$work/rapidjson/include" -c "$f" -o "${f%.cpp}.o"
done
clang $flags -c discord_register_osx.m -o discord_register_osx.o
clang++ -arch arm64 -arch x86_64 -mmacosx-version-min=11.0 -dynamiclib ./*.o \
    -framework AppKit -framework CoreServices -install_name @rpath/libdiscord-rpc.dylib -o "$out"
strip -x "$out"
codesign -f -s - "$out"
