spurfile <<'EOF'
ok:
  echo fine

broken:
  if true; then
    echo never closed
EOF

run --check ok
assert_status 0
if [ -s stderr ]; then fail "stderr is not empty"; fi

run --check broken
assert_status 65
assert_stderr_has 'spur broken:'
