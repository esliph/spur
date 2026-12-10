# An SPUR_TEST_AWK that cannot be found is a usage error before any case
# runs.
# $shell_under_test comes from tests/run.sh.
# shellcheck disable=SC2154
fake_suite
printf ':\n' >fake/tests/cases/a-one.sh

capture env SPUR_TEST_AWK=no-such-awk-here "$shell_under_test" fake/tests/run.sh

assert_status 64
assert_stderr_has 'SPUR_TEST_AWK: cannot find no-such-awk-here'
assert_stdout_lacks 'passed'
