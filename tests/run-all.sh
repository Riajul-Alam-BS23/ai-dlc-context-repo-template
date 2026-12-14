#!/usr/bin/env bash
# Run every test script. These tests are for the template itself, not for a project made from it.
set -u
here="$(cd "$(dirname "$0")" && pwd)"
failed=0
for t in "$here"/test-*.sh; do
  echo "== $(basename "$t")"
  bash "$t" || failed=1
  echo ""
done
if [ "$failed" -ne 0 ]; then
  echo "SOME TESTS FAILED"
  exit 1
fi
echo "ALL TESTS PASSED"
