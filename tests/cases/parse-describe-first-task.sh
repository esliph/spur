spurfile <<'EOF'
VAR=1
## Documents build.
build: ## build it
  echo building
EOF

run --describe build

assert_status 0
assert_stdout_is <<'EOF'
build: build it

Documents build.
EOF
