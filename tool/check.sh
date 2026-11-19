#!/bin/zsh
# Analyze + test, writing results to build/ so they can be read afterwards.
cd "$(dirname "$0")/.."
F=/Users/theavy/fvm/versions/3.38.0/bin/flutter
$F analyze > build/analyze.txt 2>&1
$F test ${@:-} > build/test.txt 2>&1
echo "analyze: $(tail -1 build/analyze.txt)"
echo "test: $(grep -oE 'All tests passed!|Some tests failed.' build/test.txt | tail -1)"
echo CHECK_DONE
