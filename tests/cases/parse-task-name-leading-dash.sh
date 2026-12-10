# The first word that starts with '-' is a runner flag, so a task named
# '-lint' could never be called: the header is refused.
spurfile <<'SPUR'
-lint:
  echo lint
SPUR

run --list

assert_status 65
assert_stderr_has 'Spurfile:1: task name cannot start with a dash: -lint'
