spurfile <<'EOF'
build:
  echo building
EOF

for mode in -n --describe --check; do
  run "$mode" buld
  assert_status 67
  assert_stderr_has 'spur: did you mean: build?'
done
