# How to run tasks from another directory or file

spur searches for `Spurfile` from the current directory upwards, and runs
every task in the Spurfile's directory. This guide covers the cases where
that is not what you want.

## Run the tasks of another directory

```sh
spur -C services/api test
```

`-C` changes directory first, then spur searches from there.

## Use a file with another name

```sh
spur -f ci/tasks.sf lint
```

The tasks run in the file's directory, `ci/`.

A `spur` call inside that file's tasks does not inherit `-f`: it searches
for a `Spurfile` from the task's directory, and finds another file, or none.
Name the file in the call:

```sh
all: ## run every check
  spur -f "$SPUR_ROOT/tasks.sf" lint
  spur -f "$SPUR_ROOT/tasks.sf" test
```

## Work on the directory you called from

A task starts in the Spurfile's directory. `SPUR_INVOCATION_DIR` holds the
directory you ran `spur` from:

```sh
fmt: ## format the shell scripts of the current directory
  cd "$SPUR_INVOCATION_DIR"
  shfmt -w ./*.sh
```

```sh
cd scripts/deploy && spur fmt
```

## Related

- [Command-line reference: finding the Spurfile](../reference/command-line.md#finding-the-spurfile)
- [Task shell reference: environment variables](../reference/task-shell.md#environment-variables)
