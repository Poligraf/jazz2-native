#!/bin/sh
# Stages, strips and zips the device package into $WORK/dist/jazz2.zip (layout of playbook 13.1). Run build.sh first.
set -e
HERE=$(cd "$(dirname "$0")" && pwd); . "$HERE/env.sh"
SRC=$(cd "$HERE/../.." && pwd); B=$WORK/build-${PGO:+pgo}; [ -z "$PGO" ] && B=$WORK/build-es2; Z=jazz2${PGO:+-pgo-$PGO}; T=$PDX/existing_toolchain_gcc_6.3.1_linaro/bin/arm-linux-gnueabihf
S=$WORK/stage/jazz2; rm -rf $WORK/stage; mkdir -p $S/pandory/jazz2 $S/roms_pandory/scripts $WORK/dist
cp $B/jazz2 $S/pandory/jazz2/jazz2; $T-strip $S/pandory/jazz2/jazz2
# Strings of the prebuilt libstdc++ (assert file names from its build machine) and the dependency path of the GL link survive
# strip; they are never read at run time. Rewritten with strings of the same length so no build-machine path ships.
perl -0pi -e 's{/home/claude/}{/usr/src/lib/}g; s{/tmp/claude}{/var/xxxxxx}g; s{\Q'"$DEPS"'\E/gl/lib/}{"/" x length("'"$DEPS"'/gl/lib/")}ge' $S/pandory/jazz2/jazz2
cp -r $SRC/Content $S/pandory/jazz2/; cp $HERE/README.device.txt $S/pandory/jazz2/README.txt; cp $SRC/LICENSE $S/pandory/jazz2/LICENSE.txt
cp $HERE/alsoft.conf $S/pandory/jazz2/alsoft.conf
[ "$PGO" = gen ] && mkdir -p $S/pandory/jazz2/pgo && echo "profile output of the instrumented game" > $S/pandory/jazz2/pgo/README.txt
cp $HERE/jazz2.sh $S/roms_pandory/scripts/jazz2.sh
chmod 755 $S/pandory/jazz2/jazz2 $S/roms_pandory/scripts/jazz2.sh
find $S -type f -not -name jazz2 -not -name jazz2.sh -exec chmod 644 {} +
rm -f $WORK/dist/$Z.zip; (cd $WORK/stage && zip -q -r -X $WORK/dist/$Z.zip jazz2)
echo "$WORK/dist/$Z.zip"
