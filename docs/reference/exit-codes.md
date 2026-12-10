# Exit codes and messages reference

The exit status of `spur` and the messages it prints.

- [Exit codes](#exit-codes)
- [Messages](#messages)
- [Suggestions for an unknown task](#suggestions-for-an-unknown-task)

## Exit codes

| Code | Meaning |
| --- | --- |
| *the task's* | The task ran. Its exit status is returned unchanged. |
| 0 | A mode that runs no task succeeded: `--list`, `--names`, `--describe`, `-n`, `--check`, `-h`, `-v`. |
| 64 | Usage error. |
| 65 | Malformed Spurfile, or `--check` found a syntax error. |
| 66 | No Spurfile found, the file given to `-f` does not exist, or the Spurfile's directory cannot be entered. |
| 67 | Unknown task. |
| 68 | Recursion detected. |
| *awk's* | awk itself failed, for instance because it is not on `PATH` (127). |

A task may itself exit with a code from 64 to 68. The caller then sees the
same code as for a runner error.

## Messages

Runner messages go to stderr, one per line, prefixed with `spur: `.

| Code | Message |
| --- | --- |
| 64 | `unknown option: OPTION` |
| 64 | `option -f requires an argument` |
| 64 | `option -C requires an argument` |
| 64 | `cannot change directory: DIR` |
| 64 | `no task given` |
| 64 | `--MODE cannot be combined with FLAGS` |
| 65 | `FILE:LINE: MESSAGE`, a parse error ([list](spurfile.md#parse-errors)) |
| 65 | the shell's syntax error, from `--check` ([format](command-line.md#--check-task)) |
| 66 | `no Spurfile found in DIR or any parent directory` |
| 66 | `FILE: no such file` |
| 66 | `cannot enter DIR` |
| 67 | `unknown task: NAME`, then the suggestions and a hint |
| 68 | `recursion detected: TASK -> TASK -> ...` |
| *awk's* | `the parser failed: awk exited with status N` |

Errors from the task shell are the shell's own messages, labelled
`spur TASK` ([format](task-shell.md#how-the-script-runs)).

## Suggestions for an unknown task

```console
$ spur buld
spur: unknown task: buld
spur: did you mean: build?
spur: run 'spur --list' to see the available tasks
```

- spur suggests up to three task names, closest first, then in file order.
- A name is suggested when it is at most N edits away from the typed name,
  where N is the typed name's length divided by three, rounded down; or when
  it starts with the typed name and the typed name has two characters or
  more. Case is ignored. An edit is an insertion, a deletion, a
  substitution, or a swap of two adjacent characters.
- With no close name, the `did you mean` line is left out.
- The last line names the command that lists the tasks
  ([after `-f` or `-C`](command-line.md#hints-after--f-or--c)).
