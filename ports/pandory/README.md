# Jazz² Resurrection for the Pandory DX (test build)

Upstream: https://github.com/deathkiller/jazz2-native, commit **fe5dc4ef7613495b0c87f8f234d7c58c857ab531** (2026-12-20).
`jazz2-pandory.patch` applies to exactly that tree.

Built with GCC 13.3 and a static libstdc++ 13.3 made against the device's glibc 2.26 (`cxxrt.sh`, playbook 5.4), so the
binary needs glibc 2.18 at most and no libstdc++ from the device. Rendering: nCine's OpenGL ES 2.0 profile on SDL2
(the device's SDL 2.0.7; `sdl207compat.h` stands in for the few later SDL calls). Dependencies built with `deps.sh`:
zlib, curl (no TLS) and OpenAL Soft (SDL2 backend); libopenmpt, lz4 and zstd are fetched by the project's own CMake.

    # 1. toolchain: clone Poligraf/pandorydx-toolchain, then:   sh ports/pandory/cxxrt.sh     (libstdc++ 13, ~5 min)
    # 2. dependencies:                                          sh ports/pandory/deps.sh
    # 3. the game (flags exactly as used for the test build):
    cmake -S . -B build-es2 -G Ninja -DCMAKE_TOOLCHAIN_FILE=$PWD/ports/pandory/gcc13_armhf.cmake \
      -DPANDORY_SDK=<toolchain clone> -DPANDORY_CXXRT=<cxxrt.sh output> "-DPANDORY_EXTRA_FLAGS=-isystem <deps>/gl/include" \
      -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="<deps>;<deps>/sdl;<deps>/gl" -DNCINE_PREFERRED_BACKEND=SDL2 \
      -DNCINE_PREFERRED_RHI=OpenGL -DNCINE_RHI_GL_PROFILE=ES2 -DNCINE_WITH_GLEW=OFF -DNCINE_WITH_ANGELSCRIPT=OFF \
      -DNCINE_WITH_BACKWARD=OFF -DNCINE_WITH_THREADS=ON -DNCINE_VERSION_FROM_GIT=OFF -DPANDORY_CABINET=ON \
      -DOPENGLES2_INCLUDE_DIR=<deps>/gl/include -DZLIB_ROOT=<deps> -DSDL2_INCLUDE_DIR=<SDL 2.0.7>/include -DSDL2_LIBRARY=<deps>/sdl/lib/libSDL2.so
    cmake --build build-es2
    # 4. the link names the GL library by path; the device has it as libGLESv2.so.2:
    patchelf --replace-needed <deps>/gl/lib/libEGL.so libGLESv2.so.2 build-es2/jazz2

Source changes: `Sources/nCine/Backends/SdlInputManager.cpp` (no `windowID` in 2.0.7 touch events),
`Sources/nCine/MainApplication.cpp` and `SdlInputManager.cpp` (include the SDL shim), `Sources/Jazz2/Input/ControlScheme.cpp` and
`CMakeLists.txt` (option `PANDORY_CABINET`: default controls for the cabinet's buttons).
