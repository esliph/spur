# A dry run runs nothing, so a task can print its own script.
spurfile <<'SPUR'
show:
  spur -n show
SPUR

run show

assert_status 0
assert_stdout_is <<'SPUR'
set -e
spur() { "$SPUR_BIN" "$@"; }
spur -n show
SPUR
