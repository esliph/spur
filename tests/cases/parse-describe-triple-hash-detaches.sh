# A "###" line between a ## block and its header is an ordinary comment, and
# detaches the block from the task as any comment does.
spurfile <<'EOF'
##########
### Heading
## First doc line.
## Second doc line.
build: ## build it
  echo building

## Kept.
### Between
deploy:
  echo deploying
EOF

run --describe deploy

assert_status 0
assert_stdout_is <<'EOF'
deploy: (no description)
EOF
