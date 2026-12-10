# The preamble is not dedented, and a "key: value" line at column zero would
# open a task, so a heredoc there is indented with tabs and opened with <<-.
printf 'cat >cfg.yml <<-END\n\tname: demo\n\tEND\n\nshow:\n  cat cfg.yml\n' >Spurfile

run show

assert_status 0
assert_stdout_is <<'SPUR'
name: demo
SPUR
