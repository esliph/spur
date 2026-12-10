# The hint after a failed check double-quotes a Spurfile path with a space,
# so it works as printed.
mkdir 'with space'
cat >'with space/Spurfile' <<'EOF'
broken:
  if true; then
EOF

run -C 'with space' --check

assert_status 65
assert_stderr_has "spur: run 'spur -f \"$PWD/with space/Spurfile\" -n broken' to see the assembled script"
