# A relative SPUR_TEST_TMPDIR names a directory from where the benchmark
# harness was started, although every scenario runs from its own directory:
# the harness still finds its result files.
# $shell_under_test comes from tests/run.sh.
# shellcheck disable=SC2154
fake_suite
cat >fake/tests/bench/hello.sh <<'EOF'
printf 'hello:\n  echo hello\n' >Spurfile
measure hello
EOF
mkdir tmp

capture env SPUR_BENCH_ITERATIONS=1 SPUR_TEST_TMPDIR=tmp \
  "$shell_under_test" fake/tests/bench/run.sh

case $stderr in
  *'no sub-second clock'*) assert_status 69 ;;
  *)
    assert_status 0
    assert_stdout_matches '^hello +1 runs '
    ;;
esac
set -- tmp/*
if [ -e "$1" ]; then fail "work directory left behind: $1"; fi
