for flag in -v --version; do
  run "$flag"
  assert_status 0
  assert_stdout_matches '^spur [0-9]+\.[0-9]+\.[0-9]+$'
done
