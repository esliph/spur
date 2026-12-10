# More workers than cases are capped at the number of cases.
# $shell_under_test comes from tests/run.sh.
# shellcheck disable=SC2154
fake_suite
printf ':\n' >fake/tests/cases/a-one.sh

capture env SPUR_TEST_JOBS=99 "$shell_under_test" fake/tests/run.sh

assert_status 0
assert_stdout_has "1 passed, 0 failed (shell: $shell_under_test, jobs: 1)"
