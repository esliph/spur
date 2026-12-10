run -z

assert_status 64
assert_stderr_has 'spur: unknown option: -z'
