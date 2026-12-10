# A heredoc whose terminator is indented with the rest of the body runs: the
# dedent puts the terminator back at column zero, where it ends the heredoc.
spurfile <<'EOF'
gen:
  cat <<TEXT
  hello from the body
  TEXT
  echo after
EOF

run gen

assert_status 0
assert_stdout_is <<'EOF'
hello from the body
after
EOF
