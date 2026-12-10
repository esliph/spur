# Lines that start like the parser's section marker stay content when they
# are in the preamble and another task's body: the task asked for gets the
# preamble unchanged and its own body only.
spurfile <<'EOF'
#spur
#spur- preamble
first:
  echo one
  #spur first
  #spur-- first

second:
  echo two

broken:
  if true; then
EOF

run -n second

assert_status 0
assert_stdout_is <<'EOF'
set -e
spur() { "$SPUR_BIN" "$@"; }
#spur
#spur- preamble
echo two
EOF
