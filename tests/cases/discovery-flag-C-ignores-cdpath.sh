# An exported CDPATH must not send -C to a directory of the same name
# elsewhere: the task inherits CDPATH untouched, so spur cannot unset it.
# $runner and $shell_under_test come from tests/run.sh.
# shellcheck disable=SC2154
mkdir -p sub elsewhere/sub
# shellcheck disable=SC2016  # $PWD is for the task shell
printf 'where:\n  echo "$PWD"\n' >sub/Spurfile
printf 'where:\n  echo wrong Spurfile\n' >elsewhere/sub/Spurfile
base=$PWD

capture env CDPATH="$base/elsewhere" "$shell_under_test" "$runner" -C sub where

assert_status 0
assert_stdout_is <<EOF
$base/sub
EOF
