# A failing assertion fails the case: run each in a subshell and expect it to
# exit non-zero.
capture printf 'a*c\n'

if (assert_stdout_has 'absent') >/dev/null; then
  fail "assert_stdout_has passed on absent text"
fi

if (assert_stdout_lacks 'a*c') >/dev/null; then
  fail "assert_stdout_lacks passed on present text"
fi
