# With one line indented by a tab and another by spaces, no prefix is common
# to both, the dedent removes nothing and a heredoc terminator never reaches
# column zero. The Spurfile is refused instead of running a broken body.
printf 'ok:\n  echo ok\n\ngen:\n\tcat <<EOF\n  hi\n  EOF\n' >Spurfile

run --list

assert_status 65
assert_stderr_has 'Spurfile:4: task body mixes tabs and spaces in its indentation: gen'
