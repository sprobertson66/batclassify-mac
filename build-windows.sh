#!/bin/bash
# Build BatClassify for Windows, self-contained, for Robat to carry.
#
# Run in MSYS2's "UCRT64" shell (https://www.msys2.org; Start menu, "MSYS2
# UCRT64"), from this folder:
#
#     ./build-windows.sh [a.wav ...]
#
# It installs what it needs with pacman (the compiler, Qt 6, libsndfile,
# libsamplerate, fftw), builds with qmake, then makes dist-windows/BatClassify:
# BatClassify.exe, the models, the GPL-3.0 licence, and every DLL it needs -
# Qt's (windeployqt) and MinGW's (found with ldd) - so it runs on a PC that
# has never had MSYS2. Given WAV files, it classifies them into
# dist-windows/check/, to compare with the Mac build's answers.
set -euo pipefail
cd "$( dirname "${BASH_SOURCE[0]}" )"

if [ "${MSYSTEM:-}" != "UCRT64" ]; then
  echo "Run this in the MSYS2 UCRT64 shell (MSYSTEM is '${MSYSTEM:-unset}')." >&2
  exit 1
fi

P=mingw-w64-ucrt-x86_64
pacman -S --needed --noconfirm \
  $P-gcc $P-make $P-qt6-base $P-qt6-tools \
  $P-libsndfile $P-libsamplerate $P-fftw

# A clean build: objects from another platform's build must not be linked.
rm -rf release debug Makefile Makefile.Release Makefile.Debug .qmake.stash
qmake6 BatClassify.pro CONFIG+=release CONFIG-=debug_and_release
mingw32-make -j"$(nproc)"

# Where qmake's Makefile leaves it. Not `ls a b | head`: ls fails for the one
# that isn't there, and with pipefail that ended the script without a word.
exe=
for f in release/BatClassify.exe BatClassify.exe; do
  [ -f "$f" ] && { exe=$f; break; }
done
[ -n "$exe" ] || { echo "No BatClassify.exe was built." >&2; exit 1; }
echo "Built $exe"

dist=dist-windows/BatClassify
rm -rf dist-windows
mkdir -p "$dist"
cp "$exe" "$dist/"
cp -r models "$dist/"
cp gpl-3.0.txt "$dist/"
# COMMIT: written into the kit this was copied from (no .git there), so
# Robat can say which source its binary came from, as the GPL asks.
[ -f COMMIT ] && cp COMMIT "$dist/"

# Qt's own DLLs and plugins. The command line needs only QtCore, but the same
# program has a window too, and windeployqt knows what that needs.
windeployqt6 --release --no-translations --no-system-d3d-compiler \
  --no-opengl-sw "$dist/BatClassify.exe"

# Then MinGW's: libsndfile, fftw, the C++ runtime and everything under them,
# for the program and each DLL and plugin, until nothing new turns up.
while :; do
  added=0
  while read -r dll; do
    name=$(basename "$dll")
    if [ ! -e "$dist/$name" ]; then
      cp "$dll" "$dist/"
      added=1
    fi
  done < <(find "$dist" -name '*.exe' -o -name '*.dll' | while read -r f; do
             ldd "$f" | awk '$3 ~ /^\/ucrt64\// {print $3}'; done | sort -u)
  [ "$added" = 0 ] && break
done

echo
echo "== $dist"
ls "$dist" | sed 's/^/  /'
du -sh "$dist"

echo
echo "== Run from the folder, with MSYS2 off the PATH"
PATH="/c/Windows/System32:/c/Windows" "$dist/BatClassify.exe" --version || {
  echo "BatClassify.exe does not run without MSYS2 (exit $?): a DLL is missing from $dist." >&2
  exit 1; }

if [ $# -gt 0 ]; then
  mkdir -p dist-windows/check
  for wav in "$@"; do
    out="dist-windows/check/$(basename "$wav").json"
    PATH="/c/Windows/System32:/c/Windows" "$dist/BatClassify.exe" -f json "$wav" > "$out" || {
      echo "BatClassify failed on $wav (exit $?)." >&2; exit 1; }
    echo "classified $wav -> $out"
  done

  # The same files through one BatClassify (--stdin, as Robat's Stage 2 runs
  # it), one copy under a folder with spaces in its name, as "Tyn y Cwm"
  # has. Paths go in as Windows paths: MSYS2 converts arguments, not stdin.
  spaced="dist-windows/check/Tyn y Cwm"
  mkdir -p "$spaced"
  cp "$1" "$spaced/"
  { for wav in "$@" "$spaced/$(basename "$1")"; do cygpath -w "$wav"; done; } |
    PATH="/c/Windows/System32:/c/Windows" "$dist/BatClassify.exe" --stdin \
      > dist-windows/check/stdin.txt || {
      echo "BatClassify --stdin failed (exit $?)." >&2; exit 1; }
  species() { grep -o '"species":{[^}]*}' "$@"; }
  for wav in "$@" "$1"; do
    species "dist-windows/check/$(basename "$wav").json"
  done > dist-windows/check/one-at-a-time.txt
  if ! cmp -s <(species dist-windows/check/stdin.txt) dist-windows/check/one-at-a-time.txt; then
    echo "BatClassify --stdin answered differently from one file at a time:" >&2
    diff <(species dist-windows/check/stdin.txt) dist-windows/check/one-at-a-time.txt >&2 || true
    exit 1
  fi
  echo "--stdin: the same $(( $# + 1 )) answers, the one under \"Tyn y Cwm\" included"
fi
echo
echo "Done. Copy dist-windows back to the Mac."
