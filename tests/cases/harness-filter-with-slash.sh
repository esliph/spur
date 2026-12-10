# A filter is a case name or a piece of one, never a path: one with a slash
# selects nothing, so it cannot reach a file outside tests/cases.
# $shell_under_test comes from tests/run.sh.
# shellcheck disable=SC2154
fake_suite
printf ':\n' >fake/tests/cases/a-one.sh

for filter in ../lib a/b; do
  capture "$shell_under_test" fake/tests/run.sh "$filter"
  assert_status 64
  assert_stderr_has "no test matches: $filter"
  assert_stdout_lacks 'ok'
done
