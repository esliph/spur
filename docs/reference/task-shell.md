# Task shell reference

What a task runs in: the script spur assembles, the shell that runs it, the
working directory, calls to other tasks, and the environment variables. The
Spurfile syntax is in [spurfile.md](spurfile.md).

- [The assembled script](#the-assembled-script)
- [How the script runs](#how-the-script-runs)
- [Calling other tasks](#calling-other-tasks)
- [Environment variables](#environment-variables)

## The assembled script

For a run of TASK, spur builds one script from these parts, in order:

1. `set -e`
2. `spur() { "$SPUR_BIN" "$@"; }`
3. The preamble, as written.
4. With `-x` only: `PS4='$ '` and `set -x`, on two lines.
5. The body of TASK, dedented.

`spur -n TASK` prints this script.

```sh
NOTES=notes.txt

add: ## add a note
  echo "$*" >> "$NOTES"
  spur show
```

```console
$ spur -n add
set -e
spur() { "$SPUR_BIN" "$@"; }
NOTES=notes.txt
echo "$*" >> "$NOTES"
spur show
```

## How the script runs

spur replaces its own process with:

```sh
sh -c "$script" "spur TASK" "$@"
```

- `sh` is the first `sh` on `PATH`.
- One shell runs the preamble and the whole body. `cd`, variables and
  functions persist from line to line.
- `set -e` is on: the first command that fails ends the task, and the task
  exits with that command's status. `set -u` is off.
- `$0` is `spur TASK`. The shell labels its errors with it:
  `spur build: line 3: ...` when `sh` is bash, `spur build: 3: ...` when it
  is dash. The line number counts lines of the assembled script.
- `"$@"` holds the task arguments, unchanged.
- stdin, stdout and stderr are the caller's.
- The working directory is the Spurfile's directory.
- No temporary file is written.
- The task's exit status is spur's exit status.

## Calling other tasks

Inside a body, `spur` is the function from the assembled script. It runs the
runner file at `SPUR_BIN`, even when another `spur` is on `PATH`.

- A called task runs in a new shell, as a separate run of spur. Variables
  that the caller set but did not export do not reach it.
- Its arguments and flags work as on the command line:
  `spur build --no-cache`, `spur -C sub build`.
- It finds its Spurfile by searching from the caller's current directory at
  the time of the call. It does not inherit `-f` or `-C`.
- Its exit status is that of the `spur` command in the caller, so under
  `set -e` a failing called task ends the caller.
- The same task may run any number of times in sequence.

### Recursion

spur exits 68 when TASK is already running for the same Spurfile in the
current call chain:

```console
$ spur loop-a
spur: recursion detected: loop-a -> loop-b -> loop-a
```

- Two tasks match when they have the same name and the same Spurfile,
  compared by physical path. A directory reached through a symbolic link
  matches its target.
- A task with the same name in another Spurfile is another task:
  `install` may call `spur -C sub install`.
- A dry run, `spur -n TASK`, runs nothing and is always allowed, even for a
  task in the chain.

## Environment variables

spur exports these variables to the task:

| Variable | Value |
| --- | --- |
| `SPUR_BIN` | Absolute path of the runner file. |
| `SPUR_ROOT` | Directory of the Spurfile. The task starts in it. |
| `SPUR_INVOCATION_DIR` | Directory spur was called from, before `-C`. |
| `SPUR_TASK` | Name of the running task. |
| `SPUR_STACK` | The call chain, one line per running task, outermost first: the task name, a space, and the physical path of its Spurfile. |

```console
$ cd sub/dir && spur where
root=/home/me/project
invoked=/home/me/project/sub/dir
task=where
stack=where /home/me/project/Spurfile
```

Every other variable of the caller's environment reaches the task
unchanged. Variable names that start with `SPUR_` or `spur_` are reserved
for spur.
