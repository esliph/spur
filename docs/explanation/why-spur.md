# About spur and the tools around it

This page is about the problem spur solves, the tools it sits next to, and
the principles that follow from its one hard constraint: nothing to
install.

## A build system used as a task runner

Most repositories have a handful of commands that everyone runs: build,
test, lint, deploy. The usual home for them is a `Makefile`, because `make`
is already installed almost everywhere and `make test` is short to type.

But `make` is a build system. Its engine is a graph of files and
timestamps, with pattern rules and built-in recipes for C. Once every target
is `.PHONY`, that engine does no work, and what is left is the dialect: a
recipe line must start with a tab; each line runs in its own shell, so a
`cd` is forgotten on the next line; a `$` meant for the shell is written
`$$`; passing arguments means a variable such as `ARGS=`; and GNU make and
BSD make disagree on the details.

## The tools that fixed it, and their price

`just` and Task were built for exactly this use. They keep the file of
named commands, drop the gotchas, and add features of their own, such as
`just`'s declared parameters and native Windows support in both.

Their price is a binary. On a laptop that is one `brew install`. In a CI
image, an Alpine container, a locked-down server or a machine without a
toolchain, it is a download per architecture, a checksum, a version to pin,
and one more thing that can be missing at the moment you need it.

## Where spur sits

spur keeps make's shape, a file of named commands at the root of the
repository, run as `spur test`. It drops make's engine and its dialect, and
it is itself a shell script, so it runs wherever `sh` runs.

|                        | make                    | just                  | Task                        | spur                          |
| ---------------------- | ----------------------- | --------------------- | --------------------------- | ----------------------------- |
| Runtime to install     | usually already present | a binary per platform | a binary per platform       | none: `sh`, `awk`, `cat`      |
| In a minimal container | not always there        | fetch the right arch  | fetch the right arch        | runs on what is already there |
| What it is             | a build system          | a task runner         | a task runner               | a task runner                 |
| Dependency graph       | yes, by timestamp       | yes, ordering         | yes, plus up-to-date checks | none, by design               |
| Argument passthrough   | none; use a variable    | declared parameters   | variables on the CLI        | `"$@"`, verbatim              |
| Native Windows         | no                      | yes                   | yes                         | no                            |

Where a binary costs nothing, `just` and Task are the richer tools, and
they are the better choice. Where files are built from other files, make or
a real build system is the right tool, and a spur task can call it. spur
wins in one place, and a lot of work happens there: a container, a CI job
or a server where you would rather add nothing.

## The principles

**Nothing to install.** The runner is one file that needs `sh`, `awk` and
`cat`, which every Unix has. It can be fetched with `curl`, or committed to
the repository, so that a fresh clone runs `./spur test` with no package
manager and no network. The constraint also shapes the code: every extra
process the runner starts is paid on every run, and again by every `spur`
that a task calls.

**The shell is the language.** A task body is a block of `sh`, not a
dialect that looks like it. `cd` and variables persist, `if`, `for` and
heredocs work as in a script, and `set -e` stops at the first failure. There
is nothing to learn beyond the shell, and nothing to escape: spur does not
expand `$` or anything else, so the text you write is the text that runs.

**Arguments belong to the task.** `spur test -k login` gives `-k login` to
the task as `"$@"`. This is the feature most often missing when a Makefile
serves as a task runner, and it costs one rule: the first word that does
not start with `-` is the task, and everything after it is the task's. That
rule is why `spur -n test` is a dry run while `spur test -n` passes `-n`
on, why short flags cannot be grouped, and why a task's help is
`spur --describe test` rather than `spur test -h`: the `-h` belongs to the
task.

**Small enough to read.** The runner is a few hundred lines, its parser
included. When it does something surprising, the answer is in a file you
can open, and it is the same file you installed.

**It runs tasks; it does not build software.** No dependency graph, no
timestamps, no pattern rules. [What the design costs](trade-offs.md) lists
what that gives up.
