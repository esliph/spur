# spur documentation

spur is a task runner in one POSIX `sh` script: it reads a `Spurfile` of
named tasks and runs the one you ask for. The documentation has four parts,
each with one job. Pick the one that matches what you are doing now.

## Tutorial

New to spur? Start here. The tutorial builds a small project from an empty
directory: a first task, a task list, arguments, a shared variable, one task
calling another, and a look at the script spur runs.

- [Your first Spurfile](tutorials/first-spurfile.md)

## How-to guides

Recipes for a specific job, for when you already know your way around a
Spurfile.

**Getting spur**

- [Install spur](how-to/install.md) on your machine, upgrade it or remove it.
- [Vendor spur into a repository](how-to/vendor.md), so that a clone runs
  the tasks with nothing to install.
- [Use spur on Windows](how-to/windows.md), through a POSIX shell.

**Writing tasks**

- [Pass arguments to a task](how-to/pass-arguments.md): forward them to a
  tool, require one, give one a default.
- [Share setup between tasks](how-to/share-setup.md): variables, functions,
  `.env` files and values the caller can override.
- [Call one task from another](how-to/chain-tasks.md), with arguments, and
  across directories.
- [Run tasks from another directory or file](how-to/other-directory.md),
  with `-C`, `-f` and `SPUR_INVOCATION_DIR`.
- [Document your tasks](how-to/document-tasks.md) with descriptions, long
  help and sections.

**Checking and integrating**

- [Check a Spurfile in CI](how-to/check-in-ci.md), on GitHub Actions or
  GitLab CI.
- [Debug a task](how-to/debug-a-task.md): print its script, trace it, find
  the command that failed.
- [Set up shell completion](how-to/shell-completion.md) for bash, zsh and
  fish.
- [Move a Makefile to spur](how-to/migrate-from-make.md), target by target.

## Reference

The exact rules, to look up while you work.

- [Spurfile](reference/spurfile.md): task headers, bodies, dedent, heredocs,
  the preamble, comments, long help, sections and parse errors.
- [Command line](reference/command-line.md): synopsis, flags, how the
  Spurfile is found, and the output of `--list`, `--names`, `--describe`,
  `-n`, `-x` and `--check`.
- [Task shell](reference/task-shell.md): the assembled script, how it runs,
  calls between tasks, recursion, and the environment variables.
- [Exit codes and messages](reference/exit-codes.md): every exit code, every
  runner message, and how unknown tasks get suggestions.

`spur --help` prints the flags and exit codes.

## Explanation

Background, to read away from the keyboard.

- [About spur and the tools around it](explanation/why-spur.md): the
  problem with make as a task runner, where spur sits next to `just` and
  Task, and the principles behind the design.
- [How a task runs](explanation/how-a-task-runs.md): the four stages of a
  run, and why one `sh -c` shapes so much of spur's behaviour.
- [What the design costs](explanation/trade-offs.md): what spur gives up on
  purpose, and why.
