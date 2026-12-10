# A relative SPUR_TEST_TMPDIR names a directory from where the harness was
# started, although every case runs from its own directory: the awk wrapper
# still comes first on PATH for the cases.
# $shell_under_test comes from tests/run.sh.
# shellcheck disable=SC2154
fake_suite
cat >fake/tests/cases/a-list.sh <<'EOF'
spurfile <<'SPUR'
greet: ## say hello
  echo hello
SPUR
run --list
assert_status 0
EOF
real_awk=$(command -v awk) || fail "no awk on PATH"
mkdir bin tmp
cat >bin/logawk <<EOF
#!/bin/sh
printf 'used\n' >>'$PWD/awk.log'
exec '$real_awk' "\$@"
EOF
chmod +x bin/logawk

capture env SPUR_TEST_TMPDIR=tmp SPUR_TEST_AWK="$PWD/bin/logawk" \
  "$shell_under_test" fake/tests/run.sh

assert_status 0
assert_stdout_has '1 passed, 0 failed'
[ -f awk.log ] || fail "the runner did not use SPUR_TEST_AWK"
set -- tmp/*
if [ -e "$1" ]; then fail "work directory left behind: $1"; fi
