# How a task runs

This page follows one run of `spur build` from the command line to the
shell, and explains why each step is the way it is. The exact rules are in
the [reference](../README.md#reference).

## Four stages

1. **Locate.** spur finds the Spurfile, searching from the current
   directory upwards, and changes to its directory. Every task runs from
   the root of the project, wherever you typed the command.
2. **Parse.** One awk program reads the Spurfile once and returns the
   preamble and the body of the task.
3. **Assemble.** spur joins a short prelude, the preamble and the dedented
   body into one script. `spur -n build` prints it.
4. **Run.** spur replaces itself with `sh -c "$script" "spur build" "$@"`.

## Why one `sh -c`

Handing the whole script to a single `sh -c` explains several behaviours
at once:

- **The body is one shell.** `cd` and variables carry over from line to
  line, unlike in make.
- **stdin stays free.** No pipe feeds the script, so a task can prompt the
  user or read from a pipe of its own.
- **There is no temporary file.** The script is an argument, not a file on
  disk.
- **Errors name the task.** The shell uses the second argument as `$0`, so
  its messages read `spur build: line 3: ...`.
- **The exit status is the task's.** spur is no longer running when the
  task ends; the shell's status is the run's status.

The cost is that spur sees the body as one block of text, not as a list of
commands. That is why it cannot hide or mark individual lines the way make
does with `@`.

## Why the runner expands nothing

A runner that substituted its own variables into the body would need an
escape for the shell's `$`, which is make's `$$`. spur leaves the text
alone. Variables are shell variables, set in the preamble or in the
environment, and the shell expands them when it runs the script. What
`spur -n` prints is exactly what runs.

## The `spur` function

The prelude defines `spur` as a function that calls the runner by its
absolute path. A task that calls `spur build` therefore runs the same file
that started it, even if another `spur` is on `PATH`. In a repository that
vendors spur, a chained call can never hand off to a different version
installed on the machine.

A chained call is a new run: it searches for its Spurfile again and does
not inherit `-f` or `-C`. Passing `-f` on would break `spur -C sub build`
inside a body.

## Two file names

spur accepts `Spurfile` and `spurfile`. On macOS and Windows the
filesystem ignores case, so either name finds the file; on Linux they are
different names. Accepting both means a project behaves the same on every
system, whichever spelling it chose.

## The recursion guard

With no dependency graph, nothing stops a task from calling itself,
directly or through other tasks. spur keeps the chain of running tasks in
`SPUR_STACK`, one line per task, and refuses a task that is already in it
for the same Spurfile.

The guard keys on the Spurfile as well as the name, so `install` can call
`spur -C sub install`: that is another task. It compares physical paths,
so a symbolic link cannot hide a real loop. And it looks only at the
current chain, so a task called twice in sequence still runs twice, which
is sometimes what you want.
