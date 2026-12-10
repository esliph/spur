# Running a task header with no body does nothing and succeeds.
spurfile <<'EOF'
READY=yes

placeholder: ## nothing yet
next:
  echo next
EOF

run placeholder

assert_status 0
assert_stdout_is <<'EOF'
EOF
