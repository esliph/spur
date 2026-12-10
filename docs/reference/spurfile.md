# Spurfile reference

The syntax of a Spurfile: tasks, bodies, the preamble, comments, and the
parse errors. How spur finds the file is in
[command-line.md](command-line.md#finding-the-spurfile); what a task runs in
is in [task-shell.md](task-shell.md).

- [Layout](#layout)
- [Task header](#task-header)
- [Body](#body)
- [Heredocs](#heredocs)
- [Preamble](#preamble)
- [Comments, long help and sections](#comments-long-help-and-sections)
- [Expansion](#expansion)
- [Line endings](#line-endings)
- [Parse errors](#parse-errors)

## Layout

A Spurfile is a preamble followed by tasks. A task is a header line at
column zero followed by its indented body.

```sh
# Everything before the first task is the preamble.
IMAGE=myapp:latest

build: ## build the image
  docker build -t "$IMAGE" "$@" .

##@ Database

## Drops the database and creates it again.
db-reset: ## recreate the database
  dropdb --if-exists app
  createdb app
```

## Task header

```
NAME: [## DESCRIPTION]
```

- A line at column zero that matches `^[A-Za-z0-9_.-]+:` is a task header.
- `NAME` is made of letters, digits, `_`, `-` and `.`: `db-reset`,
  `docker.build`, `test_unit`.
- `NAME` cannot start with `-`: on the command line a word that starts with
  `-` is a runner flag, so such a task could never be called. Its header
  exits 65.
- After the colon, only whitespace and an optional `## DESCRIPTION` are
  allowed. Anything else is an error: `build: deps` exits 65.
- `DESCRIPTION` is the text after `##`, trimmed. `--list` and `--describe`
  show it. It is optional.
- A name appears once per Spurfile. A second header with the same name
  exits 65.

## Body

- The body is every line after the header up to the next line with content
  at column zero.
- Body lines are indented with spaces or tabs.
- Blank lines inside the body belong to it. Trailing blank lines are
  dropped.
- Before the body runs, spur removes the longest leading whitespace that
  all its non-blank lines share. Lines indented deeper keep the extra
  indentation.
- At least one non-blank line must be indented by exactly that shared
  whitespace. A body that indents one line with a tab and another with
  spaces shares none, and exits 65.
- A line at column zero after a body must be a task header or a comment.
  Any other line exits 65.
- A comment at column zero ends the body. An indented line after it, before
  the next header, exits 65. A comment that belongs to the body is
  indented with it.
- A task may have an empty body.

```sh
deploy:
  for host in web1 web2; do
    # this comment is part of the body
    ssh "$host" ./restart
  done
```

## Heredocs

A heredoc terminator is written at the body's indentation. Dedent moves it
to column zero.

```sh
greet:
  cat <<EOF
    indented by two in the output
  EOF
```

```console
$ spur greet
  indented by two in the output
```

A terminator written at column zero in the Spurfile is not part of the body:
it is the next line of the Spurfile, and exits 65 (`expected a task
header`). A heredoc whose terminator never appears in the body is reported
by `spur --check` as `here-document not terminated`.

## Preamble

- The preamble is every line before the first task header, comments
  included. Trailing blank lines are dropped.
- The preamble runs at the start of every task, before the body, in the
  same shell.
- Lines in the preamble may start at column zero or be indented.
- The preamble is not dedented, and a line at column zero that looks like a
  task header opens a task, even inside a heredoc. Indent a heredoc's lines
  in the preamble with tabs and open it with `<<-`, which strips them.
- The `##` long help of the first task stands before its header, so it is
  part of the preamble and appears in `spur -n`.

## Comments, long help and sections

| Line at column zero | Meaning |
| --- | --- |
| `# text` | A comment. |
| `## text` | Long help of the task whose header follows it directly. |
| `##@ Title` | Opens a section of `--list`. |
| `### text`, or more `#` | A comment. Never part of a long help. |

To the shell, all of them are comments.

Long help:

- The block of `##` lines must end on the line just above the header. A
  blank line, a `#` or `###` comment, or a `##@` line between them detaches
  it.
- Each line loses `##` and the space after it. The rest, indentation
  included, is printed as written. A bare `##` prints an empty line.
- `spur --describe TASK` prints it
  ([format](command-line.md#--describe-task)).

Sections:

- `--list` shows each task under the title of the last `##@` line before it.
- Tasks before the first `##@`, and tasks after a `##@` with no title, are
  listed under `Tasks`.
- A section with no tasks is not listed.

## Expansion

spur expands nothing. `$VAR`, `${x:-y}`, `$(cmd)`, `$$`, backslashes and
quotes reach the task shell byte for byte.

## Line endings

A Spurfile may use LF or CRLF line endings. spur removes a carriage return
at the end of each line before parsing.

## Parse errors

Every parse error exits 65 and prints the file name and the line number:

```console
$ spur build
spur: Spurfile:4: task header takes no prerequisites: build
```

| Message | Cause |
| --- | --- |
| `task header takes no prerequisites: NAME` | Text other than `## DESCRIPTION` after a header's colon. |
| `task name cannot start with a dash: NAME` | A header whose name starts with `-`. |
| `task body mixes tabs and spaces in its indentation: NAME` | No body line is indented by exactly the whitespace all of them share. Reported at the header's line. |
| `duplicate task: NAME` | A second header with the same name. |
| `syntax error: expected a task header` | After the first task, a line at column zero that is neither a header nor a comment. |
| `indented line does not belong to any task` | An indented line after a column-zero comment that follows a body. |

Shell syntax inside bodies is not checked by the parser. `spur --check`
checks it ([`--check`](command-line.md#--check-task)).
