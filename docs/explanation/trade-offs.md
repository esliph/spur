# What the design costs

spur's design gives some things up on purpose. None of the items below is
planned work: each follows from a choice described in
[About spur](why-spur.md) or [How a task runs](how-a-task-runs.md), and
removing it would undo that choice.

## A task can run more than once

With no dependency graph there is no deduplication. If `build` calls
`deps` and `lint` calls `deps`, a task that calls both runs `deps` twice.
In return, every call is explicit and visible in the body, and arguments
pass to a called task exactly as on the command line.

## No parallel runs and no incremental rebuilds

Both need a graph: parallelism to know what is independent, incremental
builds to know what is stale. `-j`, timestamps and pattern rules are
outside spur's scope, not missing from this version. To compile software,
use make or CMake, and call them from a task.

## A dry run does not follow calls

`spur -n` shows the script of the task you named. A `spur deps` inside it
happens at run time, and to find it ahead of time spur would have to
interpret shell, which is the job it hands to the shell.

## No per-line `@`

make runs a recipe one line at a time, so it can hide or show each line.
spur gives the whole body to one shell and does not know where each command
starts. Tracing is all or nothing with `-x`, or under the task's own
control with `set -x` ([How to debug a task](../how-to/debug-a-task.md)).

## The preamble runs for every task

The preamble is how tasks share setup, and it runs in every task's shell,
including every called task's. Assignments, functions and a `.env` file
cost nothing. Real work there is paid on every run.

## Chained calls do not inherit `-f`

A `spur` call inside a task searches for its Spurfile again. A file used
with `-f` has to name itself in its own calls
([How to run tasks from another directory or file](../how-to/other-directory.md)).
Passing `-f` on would break `spur -C sub build` inside a body.

## No native Windows

spur needs a POSIX shell: Git Bash, MSYS2, WSL or Cygwin, the same as make.
"Portable" here means *runs on any Unix, under any POSIX shell, with no
runtime installed*, not *runs natively everywhere*.

## Runner errors and task errors share a range

A task's exit status passes through unchanged, so a CI job sees what the
test tool returned. spur's own errors use 64 to 68, the range that
`sysexits.h` reserves for usage and input errors and that ordinary tools
seldom return. A script can then tell "the Spurfile is broken" (65) from
"the tests failed" (1). The separation is a convention, not a guarantee: a
task that itself exits 65 looks the same to the caller.
