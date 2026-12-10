# An exported CDPATH must not send a relative -f to a directory of the same
# name elsewhere.
# $runner and $shell_under_test come from tests/run.sh.
# shellcheck disable=SC2154
mkdir -p conf elsewhere/conf
printf 'build:\n  echo hi\n' >conf/custom.spur
printf 'build:\n  echo hi\n' >elsewhere/conf/custom.spur
base=$PWD

capture env CDPATH="$base/elsewhere" "$shell_under_test" "$runner" -f conf/custom.spur --list

assert_status 0
assert_stdout_is <<EOF
Spurfile: $base/conf/custom.spur

Tasks
  build
EOF
