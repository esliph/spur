# An empty SPUR_TEST_JOBS means unset.
# $shell_under_test comes from tests/run.sh.
# shellcheck disable=SC2154
fake_suite
printf ':\n' >fake/tests/cases/a-one.sh

capture env SPUR_TEST_JOBS= "$shell_under_test" fake/tests/run.sh

assert_status 0
assert_stdout_has '1 passed, 0 failed'
