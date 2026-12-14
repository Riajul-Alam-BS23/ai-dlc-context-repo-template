#!/usr/bin/env bash
# Tiny test helpers. Sourced by the test scripts.

TESTS_FAILED=0
TESTS_PASSED=0

pass() { TESTS_PASSED=$((TESTS_PASSED + 1)); echo "  ok    $1"; }
fail() { TESTS_FAILED=$((TESTS_FAILED + 1)); echo "  FAIL  $1"; }

assert_contains() { # file pattern message
  if grep -qE -- "$2" "$1"; then pass "$3"; else fail "$3 (expected /$2/ in $1)"; sed 's/^/        | /' "$1" | head -40; fi
}

assert_not_contains() { # file pattern message
  if grep -qE -- "$2" "$1"; then fail "$3 (did not expect /$2/ in $1)"; sed 's/^/        | /' "$1" | head -40; else pass "$3"; fi
}

assert_exit() { # expected actual message
  if [ "$1" = "$2" ]; then pass "$3"; else fail "$3 (exit $2, expected $1)"; fi
}

assert_file() { # path message
  if [ -f "$1" ]; then pass "$2"; else fail "$2 (missing $1)"; fi
}

assert_no_file() { # path message
  if [ ! -f "$1" ]; then pass "$2"; else fail "$2 (unexpected $1)"; fi
}

# Copy the template (without git history or generated folders) into a folder.
copy_template() { # source-root destination
  mkdir -p "$2"
  (cd "$1" && tar --exclude=./.git --exclude=./site --exclude=./site-src -cf - .) | (cd "$2" && tar -xf -)
}

git_commit_all() { # dir message
  git -C "$1" add -A
  git -C "$1" -c user.name=test -c user.email=test@example.com commit -q -m "$2"
}

finish() {
  echo ""
  if [ "$TESTS_FAILED" -gt 0 ]; then
    echo "FAILED: $TESTS_FAILED failed, $TESTS_PASSED passed"
    exit 1
  fi
  echo "PASSED: $TESTS_PASSED checks"
}
