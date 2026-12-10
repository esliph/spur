# The harness itself: an argument that is no case name is a substring filter.
# Only cases that never start the harness again may be selected here.
# $root and $shell_under_test come from tests/run.sh.
# shellcheck disable=SC2154
capture "$shell_under_test" "$root/tests/run.sh" discovery-flag-f-

assert_status 0
assert_stdout_has 'ok   discovery-flag-f-missing'
# discovery-flag-f does not contain "discovery-flag-f-", so the filter leaves
# it out; its report line would end right after the name.
if grep -qx 'ok   discovery-flag-f' stdout; then
  fail "the substring filter selected discovery-flag-f"
fi
