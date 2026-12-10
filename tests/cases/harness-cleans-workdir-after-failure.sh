# The harness removes its work directory after a failing run too. The
# directory's path holds a space, so every use of it must be quoted.
# $shell_under_test comes from tests/run.sh.
# shellcheck disable=SC2154
fake_suite
printf 'exit 1\n' >fake/tests/cases/a-fail.sh
mkdir 'tmp dir'

capture env SPUR_TEST_TMPDIR="$PWD/tmp dir" "$shell_under_test" fake/tests/run.sh

assert_status 1
set -- 'tmp dir'/*
if [ -e "$1" ]; then fail "left behind by a failing run: $1"; fi
