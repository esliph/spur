# Without awk the runner cannot parse, and says so instead of printing an
# empty diagnostic. awk's own status is kept.
# $runner and $shell_under_test come from tests/run.sh.
# shellcheck disable=SC2154
spurfile <<'SPUR'
build:
  echo building
SPUR
# A wrapper per tool rather than a symlink: under MSYS (Git Bash) a copied
# binary no longer finds the DLLs that sit next to the original.
mkdir bin
real=$(command -v sh) || fail "no sh on PATH"
# shellcheck disable=SC2016  # "$@" is for the wrapper, not expanded here
printf '#!/bin/sh\nexec '\''%s'\'' "$@"\n' "$real" >bin/sh
chmod +x bin/sh
shell=$(command -v "$shell_under_test") || fail "cannot resolve $shell_under_test"

capture env PATH="$PWD/bin" "$shell" "$runner" build

assert_status 127
assert_stderr_has 'spur: the parser failed: awk exited with status 127'
