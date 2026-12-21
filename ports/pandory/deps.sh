#!/bin/sh
# Cross-builds zlib, curl (no TLS) and OpenAL Soft (SDL2 backend) with the GCC 13 route into $DEPS.
set -e
W=/home/claude/work; DEPS=${DEPS:-/home/claude/deps}; SRC=/home/claude/depsrc; P=/home/claude/pdx
TC="-DCMAKE_TOOLCHAIN_FILE=$W/j2tc/gcc13_armhf.cmake -DPANDORY_SDK=$P -DPANDORY_CXXRT=/home/claude/cxxrt -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=$DEPS -DCMAKE_POSITION_INDEPENDENT_CODE=ON"
mkdir -p $SRC $DEPS && cd $SRC
[ -d zlib ] || git clone -q --depth 1 --branch v1.3.1 https://github.com/madler/zlib zlib
cmake -S zlib -B zlib/b -G Ninja $TC -DZLIB_BUILD_EXAMPLES=OFF -DBUILD_SHARED_LIBS=OFF >/dev/null && cmake --build zlib/b >/dev/null && cmake --install zlib/b >/dev/null
echo zlib-ok
[ -d curl ] || git clone -q --depth 1 --branch curl-8_11_1 https://github.com/curl/curl curl
cmake -S curl -B curl/b -G Ninja $TC -DBUILD_SHARED_LIBS=OFF -DBUILD_CURL_EXE=OFF -DBUILD_TESTING=OFF -DCURL_USE_OPENSSL=OFF -DCURL_USE_MBEDTLS=OFF -DCURL_USE_LIBPSL=OFF -DCURL_USE_LIBSSH2=OFF -DCURL_DISABLE_LDAP=ON -DUSE_NGHTTP2=OFF -DCURL_ZSTD=OFF -DCURL_BROTLI=OFF -DCURL_USE_LIBIDN2=OFF -DZLIB_ROOT=$DEPS -DCMAKE_PREFIX_PATH=$DEPS -DCURL_ENABLE_SSL=OFF >/dev/null && cmake --build curl/b >/dev/null && cmake --install curl/b >/dev/null
echo curl-ok
[ -d openal-soft ] || git clone -q --depth 1 --branch 1.24.3 https://github.com/kcat/openal-soft openal-soft
mkdir -p $DEPS/sdl/lib && ln -sf $P/libraries_from_pandoradx/libSDL2-2.0.so.0 $DEPS/sdl/lib/libSDL2.so
cmake -S openal-soft -B openal-soft/b -G Ninja $TC -DLIBTYPE=STATIC -DALSOFT_UTILS=OFF -DALSOFT_EXAMPLES=OFF -DALSOFT_TESTS=OFF -DALSOFT_INSTALL=ON -DALSOFT_BACKEND_ALSA=OFF -DALSOFT_BACKEND_OSS=OFF -DALSOFT_BACKEND_PULSEAUDIO=OFF -DALSOFT_BACKEND_PIPEWIRE=OFF -DALSOFT_BACKEND_JACK=OFF -DALSOFT_BACKEND_PORTAUDIO=OFF -DALSOFT_BACKEND_SDL2=ON -DALSOFT_BACKEND_WAVE=OFF -DALSOFT_BACKEND_SOLARIS=OFF -DALSOFT_REQUIRE_SDL2=ON -DSDL2_INCLUDE_DIR=/home/claude/sdl207/include -DSDL2_LIBRARY=$DEPS/sdl/lib/libSDL2.so -DALSOFT_EMBED_HRTF_DATA=OFF -DALSOFT_NO_CONFIG_UTIL=ON >/dev/null && cmake --build openal-soft/b >/dev/null && cmake --install openal-soft/b >/dev/null
echo openal-ok
echo DEPS-DONE
