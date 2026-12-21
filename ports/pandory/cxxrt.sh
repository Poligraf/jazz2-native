#!/bin/sh
# Builds libstdc++ 13.3 (static) against the device-era glibc of the Linaro sysroot (playbook 5.4).
set -e
SDK=${SDK:-/home/claude/pdx}
SR=$SDK/existing_toolchain_gcc_6.3.1_linaro/arm-linux-gnueabihf/libc
GCCSRC=${GCCSRC:-/home/claude/gccsrc}
OUT=${OUT:-/home/claude/cxxrt}
B=${B:-/home/claude/cxxrt-build}
GX=$(dirname "$(arm-linux-gnueabihf-gcc -print-file-name=include)")
ARCH="-mcpu=cortex-a7 -mfpu=neon-vfpv4 -mfloat-abi=hard"
mkdir -p $B/gthr $B/bin
cp $GCCSRC/libgcc/gthr.h $B/gthr/gthr.h
cp $GCCSRC/libgcc/gthr-posix.h $B/gthr/gthr-default.h
COMMON="--sysroot=$SR -nostdinc $ARCH -I$B/gthr -isystem $GX/include -isystem $GX/include-fixed -isystem $SR/usr/include"
printf '#!/bin/sh\nexec arm-linux-gnueabihf-gcc %s "$@" -B%s/usr/lib/ -L%s/usr/lib -L%s/lib -static-libgcc\n' "$COMMON" "$SR" "$SR" "$SR" > $B/bin/cc
printf '#!/bin/sh\nexec arm-linux-gnueabihf-g++ %s "$@" -B%s/usr/lib/ -L%s/usr/lib -L%s/lib -static-libgcc\n' "$COMMON" "$SR" "$SR" "$SR" > $B/bin/cxx
chmod +x $B/bin/cc $B/bin/cxx
cd $B && rm -rf build && mkdir build && cd build
CC=$B/bin/cc CXX=$B/bin/cxx CFLAGS="-O2" CXXFLAGS="-O2" \
$GCCSRC/libstdc++-v3/configure --host=arm-linux-gnueabihf --build=$($GCCSRC/config.guess) \
  --disable-shared --enable-static --disable-multilib --disable-libstdcxx-pch --disable-libstdcxx-dual-abi \
  --with-default-libstdcxx-abi=new --disable-nls --prefix=$OUT
grep -q "define _GLIBCXX_HAS_GTHREADS 1" include/arm-linux-gnueabihf/bits/c++config.h || grep -q "define _GLIBCXX_HAS_GTHREADS 1" include/bits/c++config.h || { echo "FAIL: no gthreads"; exit 1; }
make -j$(nproc)
make install
echo CXXRT-DONE
