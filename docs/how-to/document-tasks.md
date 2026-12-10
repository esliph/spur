# How to document your tasks

spur reads three kinds of comments: a one-line description, a long help,
and section titles. To the shell they are ordinary comments.

## Give a task a one-line description

Write it after `##` on the header line. `spur` and `spur --list` show it:

```sh
test: ## run the tests
  pytest -q "$@"
```

## Give a task a long help

Write `##` lines directly above the header, with no blank line between
them. `spur --describe` prints them:

```sh
## Arguments go to pytest:
##   spur test -k login -vv
test: ## run the tests
  pytest -q "$@"
```

```console
$ spur --describe test
test: run the tests

Arguments go to pytest:
  spur test -k login -vv
```

To keep a comment out of the long help, write it with one `#` or with
three, or leave a blank line before the `##` block.

## Group tasks into sections

Put a `##@ Title` line before the tasks of each section:

```sh
##@ Development
test: ## run the tests
  pytest -q "$@"

##@ Database
db-reset: ## recreate the database
  dropdb --if-exists app
  createdb app
```

```console
$ spur
Spurfile: /home/me/project/Spurfile

Development
  test       run the tests

Database
  db-reset   recreate the database
```

A `##@` line with no title puts the tasks after it back under `Tasks`.

## Related

- [Spurfile reference: comments, long help and sections](../reference/spurfile.md#comments-long-help-and-sections)
- [Command-line reference: `--describe`](../reference/command-line.md#--describe-task)
