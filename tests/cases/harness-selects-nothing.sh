# The harness itself: an argument that selects nothing is a usage error, not
# a green "0 passed".
# Only cases that never start the harness again may be selected here.
# $root and $shell_under_test come from tests/run.sh.
# shellcheck disable=SC2154
capture "$shell_under_test" "$root/tests/run.sh" no-such-case

assert_status 64
assert_stdout_lacks 'passed'
assert_stderr_has 'no test matches: no-such-case'
