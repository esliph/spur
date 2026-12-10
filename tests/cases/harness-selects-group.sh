# The harness itself: the prefixes group cases by theme, and a prefix selects
# the whole group.
# Only cases that never start the harness again may be selected here.
# $root and $shell_under_test come from tests/run.sh.
# shellcheck disable=SC2154
group=0
# shellcheck disable=SC2034  # f only drives the loop that counts the files
for f in "$root"/tests/cases/cli-*.sh; do group=$((group + 1)); done

capture "$shell_under_test" "$root/tests/run.sh" cli-

assert_status 0
assert_stdout_has "$group passed, 0 failed"
