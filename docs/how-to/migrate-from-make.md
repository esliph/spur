# How to move a Makefile to spur

This guide moves the targets you use as commands (`make test`,
`make deploy`) to a Spurfile. Keep make for targets that build files from
other files; a spur task can call it.

## Move the targets

1. Create a `Spurfile` next to the `Makefile`.
2. Move variables and `include`s into the preamble, before the first task.
3. For each `.PHONY` target, write a task with the same name and translate
   its recipe with the table below.
4. Run `spur --check`, then run each task and compare with `make`.
5. Delete the moved targets from the Makefile, or the Makefile itself.

## Translation table

| make | spur |
| --- | --- |
| `make TARGET` | `spur TASK` |
| recipe lines indented with a tab | body lines indented with spaces or a tab, not both in one task |
| one shell per recipe line | one shell for the whole body: `cd` and variables persist |
| `$$var`, `$$(cmd)` | `$var`, `$(cmd)` |
| `$(VAR)` for a make variable | `$VAR`, set in the preamble |
| `.PHONY: target` | nothing: every task is a command |
| `@command` | `command`: spur prints no commands unless run with `-x` |
| `-command` | `command \|\| true` |
| `target: dep1 dep2` | `spur dep1` and `spur dep2` as the first lines of the body |
| `include file.mk` | `. ./file.sh` in the preamble |
| `ifeq`, `ifdef` | `if [ ... ]; then ... fi` |
| `$(MAKE) -C sub target` | `spur -C sub task` |
| `make test ARGS='-k x'` | `spur test -k x`, with `"$@"` in the body |

## Example

Before:

```make
IMAGE ?= myapp:latest

.PHONY: build test

build:
	docker build -t $(IMAGE) .

test: build
	@echo "running tests"
	cd tests && pytest -q $(ARGS)
```

After:

```sh
: "${IMAGE:=myapp:latest}"

build: ## build the image
  docker build -t "$IMAGE" .

test: ## run the tests
  spur build
  echo "running tests"
  cd tests
  pytest -q "$@"
```

## Keep make for real builds

```sh
native: ## compile the C extension
  make -C native
```

## Related

- [Explanation: what the design costs](../explanation/trade-offs.md), for
  what spur does not do that make does
