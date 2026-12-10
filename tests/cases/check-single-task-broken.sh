spurfile <<'EOF'
ok:
  echo fine

broken:
  if true; then
    echo never closed
EOF

run --check broken

assert_status 65
assert_stderr_has 'spur broken:'
