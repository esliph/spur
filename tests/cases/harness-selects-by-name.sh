# The harness itself: an exact name runs that case alone, even when other
# names contain it.
# Only cases that never start the harness again may be selected here.
# $root and $shell_under_test come from tests/run.sh.
# shellcheck disable=SC2154
for name in discovery-flag-f cli-version; do
  capture "$shell_under_test" "$root/tests/run.sh" "$name"
  assert_status 0
  assert_stdout_has "ok   $name"
  assert_stdout_lacks "$name-"
  assert_stdout_has '1 passed, 0 failed'
done
