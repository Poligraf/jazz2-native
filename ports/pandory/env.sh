# Source this: sh scripts below do it themselves. Paths of the Pandory port build on the host PC (CLAUDE.md 1).
PDX=${PDX:-/opt/pandorydx}
KIT=${KIT:-$PDX/ports/.cache/cps2-kit/pandory-cps2-builder}   # GCC 13.3 + libstdc++ 13 (static, glibc 2.26 era)
WORK=${WORK:-$PDX/ports/jazz2}
DEPS=${DEPS:-$WORK/deps}
SDL207=${SDL207:-$PDX/ports/.cache/sdl207}
export PATH="$KIT/sdk/gcc13/usr/bin:$PATH"
export LD_LIBRARY_PATH="$KIT/sdk/gcc13/host-lib"
