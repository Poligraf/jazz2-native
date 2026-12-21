#!/bin/sh
# Profile-guided build. The game needs a GL window, so it cannot be trained under qemu: train on the device.
#   sh pgo.sh gen            build the instrumented game -> dist/jazz2-pgo-gen.zip  (copy to the card, play, Quit from the menu)
#   sh pgo.sh use <folder>   <folder> = the card's pandory/jazz2/pgo (copied back); rebuild optimized -> dist/jazz2-pgo-use.zip
set -e
HERE=$(cd "$(dirname "$0")" && pwd); . "$HERE/env.sh"
case "$1" in
gen)
  rm -rf $WORK/build-pgo; PGO=gen sh "$HERE/build.sh"; PGO=gen sh "$HERE/package.sh" ;;
use)
  [ -d "$2" ] || { echo "usage: pgo.sh use <folder with the .gcda files>"; exit 1; }
  # the objects must sit at the same paths as in the instrumented build: rebuild in the same folder
  rm -rf $WORK/build-pgo; mkdir -p $WORK/pgo-data; rm -rf $WORK/pgo-data/*; cp -r "$2"/. $WORK/pgo-data/
  G=$(find $WORK/pgo-data -type d -name build-pgo | head -1); [ -n "$G" ] || { echo "no build-pgo tree in $2 (GCOV_PREFIX layout)"; exit 1; }
  mkdir -p $WORK/build-pgo && cp -r "$G"/. $WORK/build-pgo/
  echo "profile files: $(find $WORK/build-pgo -name '*.gcda' | wc -l)"
  PGO=use sh "$HERE/build.sh"; PGO=use sh "$HERE/package.sh" ;;
*) echo "usage: pgo.sh gen | use <folder>"; exit 1 ;;
esac
