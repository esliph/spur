# A runner started by a relative path keeps its own absolute path in SPUR_BIN
# when CDPATH is exported, so a chained spur finds it.
# $runner and $shell_under_test come from tests/run.sh.
# shellcheck disable=SC2154
mkdir -p tools elsewhere/tools
cp "$runner" tools/spur
spurfile <<'SPUR'
bin:
  echo "$SPUR_BIN"
SPUR
base=$PWD

capture env CDPATH="$base/elsewhere" "$shell_under_test" tools/spur bin

assert_status 0
assert_stdout_is <<EOF
$base/tools/spur
EOF
