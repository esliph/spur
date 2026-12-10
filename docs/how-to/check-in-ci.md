# How to check a Spurfile in CI

`spur --check` parses every task with `sh -n` and runs nothing. It exits 65
when a task has a shell syntax error, such as an `if` without `fi` or a
heredoc that is never closed, and prints nothing when all is well.

These examples assume spur is vendored at the root of the repository
([How to vendor spur into a repository](vendor.md)).

## GitHub Actions

```yaml
name: ci
on: [push, pull_request]

jobs:
  check:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - run: ./spur --check
      - run: ./spur test
```

## GitLab CI

spur needs only `sh`, `awk` and `cat`, which the Alpine image has:

```yaml
check:
  image: alpine:latest
  script:
    - ./spur --check
    - ./spur test
```

## Without a vendored runner

Download it in the job before the first call:

```sh
curl -fsSL https://raw.githubusercontent.com/esliph/spur/v0.3.1/spur -o spur
chmod +x spur
./spur --check
```

## Check a single task

```sh
./spur --check deploy
```

## What `--check` does not catch

A misspelled command, a missing tool or an unset variable passes the check.
Running the tasks in CI catches those.

## Related

- [Command-line reference: `--check`](../reference/command-line.md#--check-task)
