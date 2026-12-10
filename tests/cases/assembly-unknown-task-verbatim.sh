# The task name reaches the parser as typed: a backslash is not an escape.
spurfile <<'SPUR'
build:
  echo building
SPUR

run 'bu\tild'

assert_status 67
assert_stderr_has 'spur: unknown task: bu\tild'
