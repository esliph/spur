# How to call one task from another

Call `spur` from the body, as you would on the command line.

## Run a task before another

```sh
build: ## build the image
  docker build -t myapp .

release: ## build, then push
  spur build
  docker push myapp
```

If `build` fails, `release` stops there.

## Pass arguments and flags

```sh
release: ## build without cache, then push
  spur build --no-cache
  docker push myapp
```

Runner flags work too: `spur -C web build` runs `build` from
`web/Spurfile`.

## Pass a value to the called task

The called task runs in a new shell. Pass a value as an argument, or export
it:

```sh
release: ## release a version
  version=${1:?usage: spur release VERSION}
  spur build "$version"
  export VERSION="$version"
  spur publish
```

A value every task needs belongs in the preamble
([How to share setup between tasks](share-setup.md)).

## Run tasks of a subdirectory

```sh
build: ## build every service
  spur -C services/api build
  spur -C services/web build
```

A task may call a task of the same name in another Spurfile.

## If you see exit code 68

A task called itself, directly or through other tasks. spur prints the
chain:

```console
$ spur deploy
spur: recursion detected: deploy -> release -> deploy
```

Break the loop: move the shared commands into a third task and call it from
both.

## Related

- [Task shell reference: calling other tasks](../reference/task-shell.md#calling-other-tasks)
