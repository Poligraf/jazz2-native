#!/bin/sh
# Cross-builds zlib, curl (no TLS) and OpenAL Soft (SDL2 backend) with the GCC 13 route into $DEPS, and makes the GLES2 folder.
# Host paths: see env.sh (defaults to /opt/pandorydx). Needs the toolchain checkout, the cps2 builder kit's GCC 13 and git/cmake/ninja.
set -e
HERE=$(cd "$(dirname "$0")" && pwd); . "$HERE/env.sh"
SRC=$WORK/depsrc; SDK=$PDX; CXXRT=$KIT/sdk/cxxrt
TC="-DCMAKE_TOOLCHAIN_FILE=$HERE/gcc13_armhf.cmake -DPANDORY_SDK=$SDK -DPANDORY_CXXRT=$CXXRT -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=$DEPS -DCMAKE_POSITION_INDEPENDENT_CODE=ON"
mkdir -p $SRC $DEPS && cd $SRC
[ -d zlib ] || git clone -q --depth 1 --branch v1.3.1 https://github.com/madler/zlib zlib
cmake -S zlib -B zlib/b -G Ninja $TC -DZLIB_BUILD_EXAMPLES=OFF -DZLIB_BUILD_SHARED=OFF -DBUILD_SHARED_LIBS=OFF >zlib/b.log 2>&1 || { echo "FAIL configure zlib: see zlib/b.log"; tail -25 zlib/b.log; exit 1; }
cmake --build zlib/b >>zlib/b.log 2>&1 || { echo "FAIL build zlib: see zlib/b.log"; tail -25 zlib/b.log; exit 1; }
cmake --install zlib/b >>zlib/b.log 2>&1 || { echo "FAIL install zlib"; exit 1; }
echo zlib-ok
[ -d curl ] || git clone -q --depth 1 --branch curl-8_11_1 https://github.com/curl/curl curl
cmake -S curl -B curl/b -G Ninja $TC -DBUILD_SHARED_LIBS=OFF -DBUILD_CURL_EXE=OFF -DBUILD_TESTING=OFF -DCURL_USE_OPENSSL=OFF -DCURL_USE_MBEDTLS=OFF -DCURL_USE_LIBPSL=OFF -DCURL_USE_LIBSSH2=OFF -DCURL_DISABLE_LDAP=ON -DUSE_NGHTTP2=OFF -DCURL_ZSTD=OFF -DCURL_BROTLI=OFF -DCURL_USE_LIBIDN2=OFF -DZLIB_ROOT=$DEPS -DCMAKE_PREFIX_PATH=$DEPS -DCURL_ENABLE_SSL=OFF -DENABLE_ARES=OFF -DUSE_LIBIDN2=OFF -DCURL_DISABLE_INSTALL=OFF >curl/b.log 2>&1 || { echo "FAIL configure curl: see curl/b.log"; tail -25 curl/b.log; exit 1; }
cmake --build curl/b >>curl/b.log 2>&1 || { echo "FAIL build curl: see curl/b.log"; tail -25 curl/b.log; exit 1; }
cmake --install curl/b >>curl/b.log 2>&1 || { echo "FAIL install curl"; exit 1; }
echo curl-ok
[ -d openal-soft ] || git clone -q --depth 1 --branch 1.24.3 https://github.com/kcat/openal-soft openal-soft
# the device's SDL (link against the real library) and the GLES2 headers (Khronos, any copy) + the device's libGLESv2 under the names the link wants
mkdir -p $DEPS/sdl/lib $DEPS/gl/include $DEPS/gl/lib
ln -sf $SDK/libraries_from_pandoradx/libSDL2-2.0.so.0 $DEPS/sdl/lib/libSDL2.so
mkdir -p $DEPS/sdl/cmake
cat > $DEPS/sdl/cmake/SDL2Config.cmake <<EOC
set(SDL2_FOUND TRUE)
set(SDL2_INCLUDE_DIRS "$SDL207/include")
set(SDL2_LIBRARIES "$DEPS/sdl/lib/libSDL2.so")
if(NOT TARGET SDL2::SDL2)
  add_library(SDL2::SDL2 SHARED IMPORTED)
  set_target_properties(SDL2::SDL2 PROPERTIES IMPORTED_LOCATION "$DEPS/sdl/lib/libSDL2.so" INTERFACE_INCLUDE_DIRECTORIES "$SDL207/include")
endif()
EOC
for d in GLES2 GLES3 EGL KHR; do [ -d /usr/include/$d ] && cp -r /usr/include/$d $DEPS/gl/include/; done
for l in libGLESv2.so libEGL.so; do ln -sf $SDK/libraries_from_pandoradx/libGLESv2.so.2 $DEPS/gl/lib/$l; done
cmake -S openal-soft -B openal-soft/b -G Ninja $TC -DLIBTYPE=STATIC -DALSOFT_UTILS=OFF -DALSOFT_EXAMPLES=OFF -DALSOFT_TESTS=OFF -DALSOFT_INSTALL=ON -DALSOFT_BACKEND_ALSA=OFF -DALSOFT_BACKEND_OSS=OFF -DALSOFT_BACKEND_PULSEAUDIO=OFF -DALSOFT_BACKEND_PIPEWIRE=OFF -DALSOFT_BACKEND_JACK=OFF -DALSOFT_BACKEND_PORTAUDIO=OFF -DALSOFT_BACKEND_SDL2=ON -DALSOFT_BACKEND_WAVE=OFF -DALSOFT_BACKEND_SOLARIS=OFF -DALSOFT_REQUIRE_SDL2=ON -DSDL2_DIR=$DEPS/sdl/cmake -DSDL2_INCLUDE_DIR=$SDL207/include -DSDL2_LIBRARY=$DEPS/sdl/lib/libSDL2.so -DALSOFT_EMBED_HRTF_DATA=OFF -DALSOFT_NO_CONFIG_UTIL=ON >openal-soft/b.log 2>&1 || { echo "FAIL configure openal-soft: see openal-soft/b.log"; tail -25 openal-soft/b.log; exit 1; }
cmake --build openal-soft/b >>openal-soft/b.log 2>&1 || { echo "FAIL build openal-soft: see openal-soft/b.log"; tail -25 openal-soft/b.log; exit 1; }
cmake --install openal-soft/b >>openal-soft/b.log 2>&1 || { echo "FAIL install openal-soft"; exit 1; }
echo openal-ok
echo DEPS-DONE
