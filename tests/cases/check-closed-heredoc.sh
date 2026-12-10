# A heredoc whose terminator is indented with the body is closed, and the
# task passes --check.
spurfile <<'EOF'
ok:
  cat <<END
  closed
  END

broken:
  cat <<END
  never closed
EOF

run --check ok

assert_status 0
