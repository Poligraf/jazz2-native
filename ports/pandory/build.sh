#!/bin/sh
# Configures and builds Jazz2 for the Pandory DX on the host PC (run deps.sh first). Output: $WORK/build-es2/jazz2 (patched, unstripped).
set -e
HERE=$(cd "$(dirname "$0")" && pwd); . "$HERE/env.sh"
SRC=$(cd "$HERE/../.." && pwd); PGO=${PGO:-}   # gen | use (see pgo.sh); empty = normal build
B=$WORK/build-es2; [ -n "$PGO" ] && B=$WORK/build-pgo
PGO_SHIM=""
if [ "$PGO" = gen ]; then arm-linux-gnueabihf-gcc -O2 -mcpu=cortex-a7 -mfpu=neon-vfpv4 -mfloat-abi=hard -c "$HERE/pgo_shim.c" -o "$WORK/pgo_shim.o"; PGO_SHIM=$WORK/pgo_shim.o; fi
# IFUNC resolvers run before the loader has relocated the profiling calls: the instrumented game dies in ld.so. Off for both PGO builds.
IFUNC=""; [ -n "$PGO" ] && IFUNC="-DDEATH_CPU_USE_IFUNC=OFF"
cmake -S "$SRC" -B "$B" -G Ninja -DCMAKE_TOOLCHAIN_FILE=$HERE/gcc13_armhf.cmake \
  -DPANDORY_SDK=$PDX -DPANDORY_CXXRT=$KIT/sdk/cxxrt $IFUNC "-DPANDORY_PGO=$PGO" "-DPANDORY_PGO_SHIM=$PGO_SHIM" "-DPANDORY_FIND_ROOTS=$DEPS;$DEPS/sdl;$DEPS/gl" "-DPANDORY_EXTRA_FLAGS=-isystem $DEPS/gl/include" \
  -DCMAKE_C_COMPILER_LAUNCHER=ccache -DCMAKE_CXX_COMPILER_LAUNCHER=ccache \
  -DCMAKE_BUILD_TYPE=Release "-DCMAKE_PREFIX_PATH=$DEPS;$DEPS/sdl;$DEPS/gl" -DNCINE_PREFERRED_BACKEND=SDL2 \
  -DNCINE_PREFERRED_RHI=OpenGL -DNCINE_RHI_GL_PROFILE=ES2 -DNCINE_WITH_GLEW=OFF -DNCINE_WITH_ANGELSCRIPT=OFF \
  -DNCINE_WITH_BACKWARD=OFF -DNCINE_WITH_THREADS=ON -DNCINE_VERSION_FROM_GIT=OFF -DPANDORY_CABINET=ON -DWITH_WEBSOCKET_TLS_BACKEND=None \
  -DOPENGLES2_INCLUDE_DIR=$DEPS/gl/include -DZLIB_ROOT=$DEPS -DSDL2_INCLUDE_DIR=$SDL207/include -DSDL2_LIBRARY=$DEPS/sdl/lib/libSDL2.so
cmake --build "$B"
# the link names the GL library by path; the device has it as libGLESv2.so.2
command -v patchelf >/dev/null && patchelf --replace-needed $DEPS/gl/lib/libEGL.so libGLESv2.so.2 "$B/jazz2" || echo "NOTE: patchelf missing; run it by hand (see README)"
