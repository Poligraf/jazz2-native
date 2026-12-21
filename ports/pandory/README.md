# Jazz² Resurrection for the Pandory DX (test build)

Upstream: https://github.com/deathkiller/jazz2-native, commit **fe5dc4ef7613495b0c87f8f234d7c58c857ab531** (2026-12-20).
`jazz2-pandory.patch` applies to exactly that tree.

Built with GCC 13.3 and a static libstdc++ 13.3 made against the device's glibc 2.26 (`cxxrt.sh`, playbook 5.4), so the
binary needs glibc 2.18 at most and no libstdc++ from the device. Rendering: nCine's OpenGL ES 2.0 profile on SDL2
(the device's SDL 2.0.7; `sdl207compat.h` stands in for the few later SDL calls). Dependencies built with `deps.sh`:
zlib, curl (no TLS) and OpenAL Soft (SDL2 backend); libopenmpt, lz4 and zstd are fetched by the project's own CMake.

Host PC build (Manjaro; defaults in `env.sh`: toolchain checkout `/opt/pandorydx`, GCC 13.3 + prebuilt static libstdc++ 13 from the
cps2recomp builder kit in `/opt/pandorydx/ports/.cache/cps2-kit`; override with `PDX=`, `KIT=`, `WORK=`). `cxxrt.sh` builds that
libstdc++ yourself when you have the GCC 13.3 sources instead of the kit.

    sh ports/pandory/deps.sh      # zlib, curl, OpenAL Soft, GLES2 folder -> $WORK/deps
    sh ports/pandory/build.sh     # configure + build -> $WORK/build-es2/jazz2 (patchelf renames the GL library)
    sh ports/pandory/package.sh   # strip, stage, zip -> $WORK/dist/jazz2.zip

Notes: `gcc13_armhf.cmake` searches only the sysroot and the cross-built dependencies (`PANDORY_FIND_ROOTS`), so x86 libraries of the
build PC are never picked up; it links `-ldl` (static OpenAL). Ogg Vorbis and MP3 are not built (not found, so off); libopenmpt,
lz4 and zstd are fetched by the project's CMake. WebSocket TLS is off (`-DWITH_WEBSOCKET_TLS_BACKEND=None`, no network on the device).

Source changes: `Sources/nCine/Backends/SdlInputManager.cpp` (no `windowID` in 2.0.7 touch events),
`Sources/nCine/MainApplication.cpp` and `SdlInputManager.cpp` (include the SDL shim), `Sources/Jazz2/Input/ControlScheme.cpp` and
`CMakeLists.txt` (option `PANDORY_CABINET`: default controls for the cabinet's buttons).
