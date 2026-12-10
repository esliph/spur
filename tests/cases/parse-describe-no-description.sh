spurfile <<'EOF'
build: ## build it
  echo building
lint:
  echo linting
## Only a long description.
fmt:
  echo formatting
EOF

run --describe lint

assert_status 0
assert_stdout_is <<'EOF'
lint: (no description)
EOF
