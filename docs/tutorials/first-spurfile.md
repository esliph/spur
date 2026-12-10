# Tutorial: your first Spurfile

In this tutorial we will build a small note-taking project with spur: one
task that adds a note, one that shows the notes, and a call from one to the
other. On the way we will list the tasks, pass arguments, and look at what
spur runs before it runs it.

It takes about ten minutes. You need a POSIX shell and `curl`. On Windows,
use Git Bash, MSYS2, WSL or Cygwin.

## 1. Get spur

First, we make a directory for the project and go into it:

```sh
mkdir notes && cd notes
```

Then we download spur into it and make it executable:

```sh
curl -fsSL https://raw.githubusercontent.com/esliph/spur/master/spur -o spur
chmod +x spur
```

Let's check that it runs:

```sh
./spur -v
```

It prints `spur` followed by a version number, such as `spur 0.3.1`.

spur is a single file, and this one lives in our project, so we call it as
`./spur`. To have `spur` available everywhere, see
[How to install spur](../how-to/install.md) once we are done.

## 2. Write a task

Create a file named `Spurfile` in the `notes` directory, with this content:

```sh
add:
  echo "$*" >> notes.txt
```

`add:` opens a task named `add`. The indented line below it is the task's
body: the commands it runs.

Now run the task, with a note after its name:

```sh
./spur add buy milk
```

It prints nothing. Let's look at the file it wrote:

```console
$ cat notes.txt
buy milk
```

Notice that the words after the task name, `buy milk`, reached the body as
`$*`.

## 3. Add a second task

We add a task that shows the notes, and give each task a description after
`##`:

```sh
add: ## add a note
  echo "$*" >> notes.txt

show: ## show the notes
  cat notes.txt
```

Run spur with no task name:

```console
$ ./spur
Spurfile: /home/me/notes/Spurfile

Tasks
  add    add a note
  show   show the notes
```

spur lists the tasks with their descriptions. The first line shows the
Spurfile it is reading; your path will differ.

Now run the new task:

```console
$ ./spur show
buy milk
```

## 4. Share a variable

Both tasks name the file `notes.txt`. Lines before the first task form the
*preamble*, which runs at the start of every task, so we move the file name
there:

```sh
NOTES=notes.txt

add: ## add a note
  echo "$*" >> "$NOTES"

show: ## show the notes
  cat "$NOTES"
```

Add a second note and show both:

```console
$ ./spur add call Ana
$ ./spur show
buy milk
call Ana
```

## 5. Write a longer body

Let's make `show` number the notes, and say so when there are none. Replace
the `show` task with this one:

```sh
show: ## show the notes
  if [ ! -s "$NOTES" ]; then
    echo "no notes yet"
    exit 0
  fi
  n=0
  while IFS= read -r note; do
    n=$((n + 1))
    echo "$n. $note"
  done < "$NOTES"
```

Run it:

```console
$ ./spur show
1. buy milk
2. call Ana
```

The whole body runs in one shell, like a script: the `if` and the loop span
several lines, and `n` keeps its value from one line to the next.

Now delete the notes and run it again:

```console
$ rm notes.txt
$ ./spur show
no notes yet
```

## 6. Call a task from another task

After adding a note, we want to see the list. Add one line to the end of
`add`:

```sh
add: ## add a note
  echo "$*" >> "$NOTES"
  spur show
```

Inside a task we write `spur`, not `./spur`: there, `spur` always means the
runner that started the task.

```console
$ ./spur add water the plants
1. water the plants
$ ./spur add buy bread
1. water the plants
2. buy bread
```

## 7. Look before running

spur can print the script a task would run, without running it:

```console
$ ./spur -n add
set -e
spur() { "$SPUR_BIN" "$@"; }
NOTES=notes.txt
echo "$*" >> "$NOTES"
spur show
```

This is everything the task runs: two lines that spur adds, then the
preamble, then the body. Notice that `$*` and `$NOTES` are exactly as we
wrote them. spur changes nothing in the text.

spur can also check every task for shell syntax errors, again without
running anything:

```console
$ ./spur --check
```

It prints nothing, which means there are none. Let's break one: delete the
line `  fi` from `show` and check again.

```console
$ ./spur --check
spur show: 11: Syntax error: end of file unexpected (expecting "fi")
spur: run 'spur -n show' to see the assembled script
```

The wording depends on your shell, but spur names the broken task and
exits with an error. Put the `fi` back, and run `./spur --check` once more
to see it pass.

Finally, let's mistype a task name:

```console
$ ./spur shw
spur: unknown task: shw
spur: did you mean: show?
spur: run 'spur --list' to see the available tasks
```

spur suggests the closest task names. Its hints always say `spur`; here we
type `./spur`.

## What we built

We have a Spurfile with a preamble and two tasks: `add` takes its note as
arguments and calls `show`, and `show` is a small shell script with a loop.
We listed the tasks, looked at the script spur assembles, and checked the
file for errors.

The finished Spurfile:

```sh
NOTES=notes.txt

add: ## add a note
  echo "$*" >> "$NOTES"
  spur show

show: ## show the notes
  if [ ! -s "$NOTES" ]; then
    echo "no notes yet"
    exit 0
  fi
  n=0
  while IFS= read -r note; do
    n=$((n + 1))
    echo "$n. $note"
  done < "$NOTES"
```

Where to go next:

- [How-to guides](../README.md#how-to-guides): install spur for every
  project, pass arguments to a tool, check a Spurfile in CI.
- [Reference](../README.md#reference): every rule of the Spurfile, every
  flag, every exit code.
- [Explanation](../README.md#explanation): why spur works this way.
