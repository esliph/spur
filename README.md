# spur

**Simple Portable Universal Runner**: a task runner in one POSIX `sh` script.

spur reads a `Spurfile` of named tasks and runs the one you ask for, in a
single shell, with your arguments passed through as `"$@"`. It needs only
`sh`, `awk` and `cat`, so it runs on any Unix, in a minimal container and
in CI with nothing to install.

spur runs tasks; it does not build software. It has no dependency graph, no
timestamp rebuilds and no pattern rules, by design.

## Example

```sh
# Spurfile
IMAGE=myapp:latest

build: ## build the image
  docker build -t "$IMAGE" .

## Arguments go to pytest:
##   spur test -k login -vv
test: ## run the tests
  spur build
  pytest -q "$@"
```

```console
$ spur
Spurfile: /home/me/project/Spurfile

Tasks
  build   build the image
  test    run the tests

$ spur test -k login -vv
```

In this example:

- `-k login -vv` reaches `pytest` as `"$@"`.
- The whole body runs in one shell, so `cd` and variables persist from line
  to line, and `set -e` stops at the first failure.
- spur expands nothing: `$IMAGE` reaches the shell as written.
- `spur build` inside a body runs another task.

## Install

Download the runner into a directory on your `PATH`:

```sh
curl -fsSL https://raw.githubusercontent.com/esliph/spur/master/spur \
  -o ~/.local/bin/spur && chmod +x ~/.local/bin/spur
```

Check it:

```console
$ spur -v
spur 0.3.1
```

To pin a version, or to commit the runner into your repository so that a
clone needs nothing installed, see
[How to install spur](docs/how-to/install.md) and
[How to vendor spur into a repository](docs/how-to/vendor.md). On Windows,
run spur from Git Bash, MSYS2, WSL or Cygwin.

## Documentation

| Part | Read it to |
| --- | --- |
| [Tutorial](docs/tutorials/first-spurfile.md) | write and run your first Spurfile, step by step |
| [How-to guides](docs/README.md#how-to-guides) | vendor spur, pass arguments, check in CI, debug a task, move from make |
| [Reference](docs/README.md#reference) | look up the Spurfile syntax, the flags, the environment and the exit codes |
| [Explanation](docs/README.md#explanation) | understand why spur exists, how a task runs, and what the design costs |

The [documentation index](docs/README.md) lists every page.

## Is spur for you?

Use spur when you want make's shape, a file of named commands at the root
of the repository, without make's gotchas, and you cannot or do not want to
install a binary.

Use something else when:

- **You build files from other files.** Use make or CMake. A spur task can
  call them.
- **A binary is fine and you want more features.** `just` and Task have
  richer features and run natively on Windows.

[What the design costs](docs/explanation/trade-offs.md) lists every
trade-off.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for the test suite, the shell matrix
and the release process. [CHANGELOG.md](CHANGELOG.md) lists what each
version changed.

## License

MIT. See [LICENSE](LICENSE).
