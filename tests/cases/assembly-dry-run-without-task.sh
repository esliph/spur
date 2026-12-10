spurfile <<'EOF'
build:
  echo building
EOF

for flag in -n -x; do
  run "$flag"
  assert_status 64
  assert_stderr_has 'spur: no task given'
done
