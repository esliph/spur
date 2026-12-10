spurfile <<'EOF'
boom:
  exit 42
EOF

run boom

assert_status 42
