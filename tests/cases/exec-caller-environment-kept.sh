# The task sees the caller's environment unchanged, apart from the SPUR_*
# variables the runner exports: the runner's own variables all start with
# spur_ or SPUR_, so they cannot overwrite a variable the caller exported.
# exec-runner-variables-namespaced keeps a new variable from escaping the
# list below.
# $runner comes from tests/run.sh.
# shellcheck disable=SC2154
spurfile <<'EOF'
show:
  for v in VERSION task mode flags head script seen last on m conflict \
      others NL HINT PRELUDE PARSER_OUT AWK_PARSER code self dir parent \
      line name chain frame check_failed list_opt dry_opt trace_opt; do
    eval "printf '%s=%s\n' \$v \"\${$v-unset}\""
  done
EOF

capture env VERSION=x task=x mode=x flags=x head=x script=x seen=x last=x \
  on=x m=x conflict=x others=x NL=x HINT=x PRELUDE=x PARSER_OUT=x \
  AWK_PARSER=x code=x self=x dir=x parent=x line=x name=x chain=x frame=x \
  check_failed=x list_opt=x dry_opt=x trace_opt=x \
  "$shell_under_test" "$runner" show

assert_status 0
assert_stdout_is <<'EOF'
VERSION=x
task=x
mode=x
flags=x
head=x
script=x
seen=x
last=x
on=x
m=x
conflict=x
others=x
NL=x
HINT=x
PRELUDE=x
PARSER_OUT=x
AWK_PARSER=x
code=x
self=x
dir=x
parent=x
line=x
name=x
chain=x
frame=x
check_failed=x
list_opt=x
dry_opt=x
trace_opt=x
EOF
