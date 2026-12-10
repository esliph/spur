# The hint after a failed check names the same Spurfile, so following it
# shows the task that failed, not a task of another file or none at all.
mkdir ci
cat >ci/tasks.spur <<'EOF'
broken:
  if true; then
EOF

run -f ci/tasks.spur --check

assert_status 65
assert_stderr_has "spur: run 'spur -f $PWD/ci/tasks.spur -n broken' to see the assembled script"
