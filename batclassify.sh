#!/bin/bash
# Convenience script to run BatClassify
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
"$DIR/BatClassify.app/Contents/MacOS/BatClassify" "$@"
