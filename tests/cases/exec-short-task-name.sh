# A task name of one or two characters runs like any other, even when it is
# the prefix of another task name.
spurfile <<'EOF'
a:
  echo a
b:
  echo b
ab:
  echo ab
EOF

for task in a ab; do
  run "$task"
  assert_status 0
  assert_stdout_is <<EOF
$task
EOF
done
