# A second capture replaces what the first one loaded.
capture printf 'a*c\n'

capture sh -c 'printf "oops\n" >&2; exit 3'

assert_status 3
assert_stderr_has 'oops'
assert_stdout_lacks 'a*c'
