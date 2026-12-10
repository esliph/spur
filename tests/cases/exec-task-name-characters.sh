spurfile <<'EOF'
db-reset: ## recreate the database
  echo db-reset

docker.build:
  echo docker.build

unit_test:
  echo unit_test

step2:
  echo step2
EOF

for task in db-reset docker.build unit_test step2; do
  run "$task"
  assert_status 0
  assert_stdout_is <<EOF
$task
EOF
done
