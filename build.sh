#!/bin/bash
# Build BatClassify on macOS. Needs the Xcode Command Line Tools and
#   brew install qt libsndfile libsamplerate fftw
#
# qmake's Makefile links against the AGL framework, which current macOS SDKs
# no longer ship, and Qt adds it too late for BatClassify.pro to remove (see
# the comment there). So: generate the Makefile, strip AGL, then make.
set -euo pipefail
cd "$( dirname "${BASH_SOURCE[0]}" )"

QMAKE="$(brew --prefix qt)/bin/qmake"
"$QMAKE" BatClassify.pro
sed -i '' 's/ -framework AGL//g' Makefile
make -j"$(sysctl -n hw.ncpu)"

./batclassify.sh --version
