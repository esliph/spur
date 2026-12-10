# How to pass arguments to a task

Every word after the task name reaches the body as `"$1"`, `"$2"` and
`"$@"`. This guide shows the common shapes.

## Forward everything to a tool

Put `"$@"` where the tool takes its arguments:

```sh
test: ## run the tests
  pytest -q "$@"
```

```sh
spur test -k login -vv    # runs: pytest -q -k login -vv
```

Words that look like spur flags are the task's too: `spur test -n` passes
`-n` to pytest. Runner flags go before the task name: `spur -x test -k
login`.

## Require an argument

Let the shell stop the task with a usage message when the argument is
missing:

```sh
deploy: ## deploy to an environment
  env=${1:?usage: spur deploy ENV}
  ./scripts/deploy.sh "$env"
```

```sh
spur deploy           # fails, and the shell prints the usage message
spur deploy staging
```

## Give an argument a default

```sh
serve: ## serve on a port, 8000 by default
  python -m http.server "${1:-8000}"
```

## Take a first argument and forward the rest

```sh
logs: ## follow the logs of a service
  service=${1:?usage: spur logs SERVICE [docker compose logs flags]}
  shift
  docker compose logs -f "$@" "$service"
```

```sh
spur logs api --tail 50
```

## Join the arguments into one string

Use `"$*"` for a message or a title:

```sh
commit: ## commit everything with a message
  git commit -am "$*"
```

```sh
spur commit fix the login redirect
```

## Related

- [Command-line reference: how arguments are split](../reference/command-line.md#synopsis)
- [How to share setup between tasks](share-setup.md), for values that come
  from the environment rather than the command line
