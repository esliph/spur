# Every name the runner assigns, loops over or reads into is in its own
# namespace, spur_ or SPUR_, so that a new variable cannot overwrite one the
# caller exported; exec-caller-environment-kept pins the names the runner
# once had. Assignments inside the awk program have spaces around "=" and
# are not matched.
# $runner comes from tests/run.sh.
# shellcheck disable=SC2154
stray=$(sed -n \
  -e 's/^[[:space:]]*\([A-Za-z_][A-Za-z0-9_]*\)=.*/\1/p' \
  -e 's/^[[:space:]]*for \([A-Za-z_][A-Za-z0-9_]*\) in .*/\1/p' \
  -e 's/.*read -r \([A-Za-z_][A-Za-z0-9_]*\).*/\1/p' \
  "$runner" | grep -v -e '^spur_' -e '^SPUR_' | sort -u)

if [ -n "$stray" ]; then fail "runner variables outside spur_/SPUR_: $stray"; fi
