# With -C, the hint after a failed check names the Spurfile by the absolute
# path -f resolved to from the -C directory.
mkdir ci
cat >ci/tasks.spur <<'EOF'
broken:
  if true; then
EOF

run -C ci -f tasks.spur --check broken

assert_status 65
assert_stderr_has "spur: run 'spur -f $PWD/ci/tasks.spur -n broken' to see the assembled script"
