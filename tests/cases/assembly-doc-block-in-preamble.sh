# Above the first task a ## block is also preamble, as any comment is.
spurfile <<'EOF'
VAR=1
## Documents build.
build: ## build it
  echo building
EOF

run -n build

assert_status 0
assert_stdout_has '## Documents build.'
