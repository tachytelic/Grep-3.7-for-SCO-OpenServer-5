#!/bin/sh
# Build GNU grep 3.7 natively on SCO OpenServer 5.0.7.
#
# Run on the SCO machine, in a writable directory.
# Output: ./install/bin/ggrep, gegrep, gfgrep — g-prefixed to coexist
# with SCO's stock /bin/grep.

set -e

SCRIPT_DIR=`cd \`dirname "$0"\` && pwd`
VERSION=3.7
TARBALL=grep-${VERSION}.tar.gz
SRCDIR=grep-${VERSION}

CC="${GCC:-${CC:-gcc}}"
export CC
PATH=/usr/gnu/bin:/usr/ccs/bin:/usr/bin:/bin
export PATH

if [ ! -f "$TARBALL" ]; then
    if which wget >/dev/null 2>&1; then
        wget --no-check-certificate "https://ftp.gnu.org/gnu/grep/${TARBALL}"
    elif which curl >/dev/null 2>&1; then
        curl -kLO "https://ftp.gnu.org/gnu/grep/${TARBALL}"
    else
        echo "ERROR: drop $TARBALL next to this script" >&2; exit 1
    fi
fi

if [ ! -d "$SRCDIR" ]; then
    /usr/bin/gunzip -c "$TARBALL" | /usr/bin/tar xf -
fi

cd "$SRCDIR"

if [ ! -f .sco_patched ]; then
    echo "Applying SCO compatibility patch..."
    /usr/bin/patch -p1 < "$SCRIPT_DIR/patches/grep-${VERSION}-sco.patch"
    touch .sco_patched
fi

SHELL_BIN=`which bash 2>/dev/null`
if [ -z "$SHELL_BIN" ]; then
    echo "ERROR: bash required as configure shell." >&2; exit 1
fi

echo "Configuring..."
FORCE_UNSAFE_CONFIGURE=1 CONFIG_SHELL=$SHELL_BIN $SHELL_BIN configure \
    --prefix="$SCRIPT_DIR/install" \
    --program-prefix=g \
    --disable-nls \
    --disable-perl-regexp \
    CC="$CC" \
    CFLAGS="-O2 -std=gnu99"

# The patch modifies lib/unistd.in.h; force regeneration of lib/unistd.h.
rm -f lib/unistd.h

echo "Compiling..."
gmake

echo "Installing to $SCRIPT_DIR/install/..."
gmake install

echo "Stripping..."
find "$SCRIPT_DIR/install" -type f -perm -u+x -exec strip {} \; 2>/dev/null || true

ls -l "$SCRIPT_DIR/install/bin/"
echo
echo "Test it:"
echo "  $SCRIPT_DIR/install/bin/ggrep --version"
echo "  echo apple banana cherry | $SCRIPT_DIR/install/bin/ggrep -E 'an|ch'"
echo
echo "To package: gtar czf grep-${VERSION}-sco.tar.gz install"
