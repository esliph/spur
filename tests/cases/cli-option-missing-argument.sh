for flag in -f -C; do
  run "$flag"
  assert_status 64
  assert_stderr_has "spur: option $flag requires an argument"
done
