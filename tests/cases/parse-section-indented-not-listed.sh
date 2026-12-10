# Only ##@ at column zero opens a section; indented, it is not listed.
spurfile <<'EOF'
build: ## build it
  echo building
  ##@ not a section
  echo done
EOF

run --list

assert_status 0
assert_stdout_lacks 'not a section'
