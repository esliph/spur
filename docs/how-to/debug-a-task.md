# How to debug a task

## See the script that runs

```sh
spur -n deploy
```

`-n` prints the assembled script, the preamble and the dedented body
included, and runs nothing. Line numbers in the task's error messages
count lines of this script.

## Trace every command

```sh
spur -x deploy
```

The shell prints each command of the body, prefixed with `$ `, before it
runs it. The preamble is not traced.

## Trace part of a body

Turn tracing on and off around the part you want:

```sh
deploy:
  ./scripts/build.sh
  set -x
  ./scripts/upload.sh
  { set +x; } 2>/dev/null
  echo "done"
```

The braces and the redirection hide the `set +x` line from the trace.

## Find which command failed

`set -e` stops the task at the first failing command, often without a
message. Run it with `-x`: the last traced command is the one that failed.
Then check the exit status:

```sh
spur deploy; echo "exit $?"
```

## Keep going after an expected failure

Add `|| true` to a command whose failure is not an error:

```sh
clean:
  docker rm -f myapp-dev || true
  rm -rf build
```

## Check the syntax without running

```sh
spur --check deploy
```

## Related

- [Command-line reference: `-n`, `-x`, `--check`](../reference/command-line.md#output-of-each-mode)
- [Task shell reference](../reference/task-shell.md)
