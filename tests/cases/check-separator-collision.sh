# Checking every task, with lines that start like the parser's section
# marker in the preamble and in a body: only the broken task is reported,
# under its own name.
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

run --check

assert_status 65
assert_stderr_has 'spur broken:'
assert_stderr_lacks 'spur first'
assert_stderr_lacks 'spur second'
assert_stderr_lacks 'spur (preamble)'
