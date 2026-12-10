# Command-line reference

The flags of `spur`, how it splits its arguments, how it finds the
Spurfile, and what each mode prints. The Spurfile syntax is in
[spurfile.md](spurfile.md); exit codes and messages are in
[exit-codes.md](exit-codes.md).

- [Synopsis](#synopsis)
- [Flags](#flags)
- [Finding the Spurfile](#finding-the-spurfile)
- [Output of each mode](#output-of-each-mode)

## Synopsis

```
spur [RUNNER FLAGS] [TASK [TASK ARGUMENTS...]]
```

- Runner flags come before the task name.
- The first argument that does not start with `-` is the task name.
- Every argument after the task name goes to the task as `"$@"`, unchanged,
  including arguments that start with `-`.
- With no task name, spur lists the tasks, as with `-l`.
- spur has no `--` separator. `spur -- build` exits 64.

```sh
spur -n test           # -n is the runner's: print the script of 'test'
spur test -n           # -n is the task's: it arrives as "$1"
spur -C api test -k x  # -C api is the runner's; -k x is the task's
```

## Flags

| Flag | Effect |
| --- | --- |
| `-f FILE` | Use FILE as the Spurfile. Do not search. |
| `-C DIR` | Change to DIR before anything else, `-f` included. |
| `-l`, `--list` | List the tasks and exit. |
| `-n` | Print the assembled script of TASK and exit without running it. |
| `-x` | Trace the commands of TASK as they run. |
| `--check` | Check the shell syntax of TASK, or of every task, and exit. Runs nothing. |
| `--names` | Print the task names and exit. |
| `--describe` | Print the description and long help of TASK and exit. |
| `-h`, `--help` | Print the help and exit 0. |
| `-v`, `--version` | Print `spur X.Y.Z` and exit 0. |

Rules:

- Short flags cannot be grouped: `-xn` is an unknown option (64).
- `-f` and `-C` take the next argument as their value.
- `-n`, `-x` and `--describe` need a task (64 without one).
- `--check`, `--names` and `--describe` cannot be combined with `-l`, `-n`,
  `-x`, or with each other (64).
- `-l` with a task name lists the tasks and ignores the name.
- `-h` and `-v` act as soon as they are read. Flags after them are not
  checked.

## Finding the Spurfile

1. With `-C DIR`, spur changes to DIR. A directory it cannot enter exits 64.
2. With `-f FILE`, spur uses FILE, relative to the directory after `-C`. A
   missing FILE exits 66.
3. Without `-f`, spur looks for a file named `Spurfile`, then `spurfile`, in
   the current directory and then in each parent directory up to `/`. The
   first one found is used. When no directory has one, spur exits 66.
4. spur changes to the directory that holds the Spurfile. Every task runs
   there, and `SPUR_ROOT` holds its path.

A relative DIR or FILE is relative to the current directory. An exported
`CDPATH` does not change that, and the task still inherits it.

A `spur` call inside a task searches again, from the task's current
directory at the time of the call. It does not inherit `-f` or `-C`.

## Output of each mode

The examples in this section run in `/home/me/project`, with this
Spurfile:

```sh
IMAGE=myapp:latest

lint: ## check the scripts
  shellcheck ./*.sh

## Builds the image. Arguments go to docker build:
##   spur build --no-cache
build: ## build the image
  docker build -t "$IMAGE" "$@" .

##@ Database
db-reset: ## recreate the database
  dropdb --if-exists app
  createdb app
```

### `--list`

Prints the path of the Spurfile, then the tasks in file order, grouped by
section. A task with a description has it in a column aligned across all
tasks.

```console
$ spur --list
Spurfile: /home/me/project/Spurfile

Tasks
  lint       check the scripts
  build      build the image

Database
  db-reset   recreate the database
```

A Spurfile with no tasks prints `  (no tasks defined)` after the path.

### `--names`

Prints the task names in file order, one per line, with nothing else. A
Spurfile with no tasks prints nothing. Errors go to stderr only.

```console
$ spur --names
lint
build
db-reset
```

### `--describe TASK`

Prints a first line, then an empty line and the long help when the task has
one. Leading empty lines of the long help are skipped.

| The task has | First line |
| --- | --- |
| a description | `TASK: DESCRIPTION` |
| a long help only | `TASK` |
| neither | `TASK: (no description)` |

```console
$ spur --describe build
build: build the image

Builds the image. Arguments go to docker build:
  spur build --no-cache
```

An unknown TASK exits 67.

### `-n TASK`

Prints the script that a run of TASK executes, to stdout, and runs nothing.
Its content is described in
[task-shell.md](task-shell.md#the-assembled-script).

```console
$ spur -n build
set -e
spur() { "$SPUR_BIN" "$@"; }
IMAGE=myapp:latest
docker build -t "$IMAGE" "$@" .
```

### `-x TASK`

Runs TASK with `PS4='$ '` and `set -x` inserted after the preamble. The
shell prints each command of the body to stderr before running it. The
preamble is not traced. Quoting in the trace depends on the shell.

```console
$ spur -x build --no-cache
$ docker build -t myapp:latest --no-cache .
```

### `--check [TASK]`

Assembles the script of TASK, or of every task, as `-n` does, and parses it
with `sh -n`, which runs nothing.

- The preamble is checked first, on its own. A syntax error there is
  reported once, labelled `spur (preamble)`, and stops the check.
- Without TASK, every task is checked and every broken one is reported.
- Each error is the shell's message, labelled `spur TASK`, followed by a
  line naming the `-n` command that shows the script.
- A heredoc with no terminator is reported as
  `spur TASK: here-document not terminated`.
- Prints nothing and exits 0 when every script parses. Exits 65 otherwise.
- Only syntax is checked. A misspelled command or an unset variable passes.

With an `fi` missing from the body of `db-reset`:

```console
$ spur --check
spur db-reset: 6: Syntax error: end of file unexpected (expecting "fi")
spur: run 'spur -n db-reset' to see the assembled script
```

The line number counts lines of the assembled script. The wording of the
error comes from the shell; this is dash's.

### Hints after `-f` or `-C`

Hint lines name a command to run next, such as `spur --list`. When the run
used `-f` or `-C`, the hint names the Spurfile by its absolute path, so the
command works from any directory:

```console
$ spur -f ci/tasks.sf nope
spur: unknown task: nope
spur: run 'spur -f /home/me/project/ci/tasks.sf --list' to see the available tasks
```
