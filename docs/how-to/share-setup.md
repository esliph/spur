# How to share setup between tasks

Put what several tasks need before the first task, in the preamble. It runs
at the start of every task, in the same shell as the body.

## Share variables and functions

```sh
IMAGE=myapp:latest

log() { printf '>> %s\n' "$*"; }

build: ## build the image
  log "building $IMAGE"
  docker build -t "$IMAGE" .

push: ## push the image
  log "pushing $IMAGE"
  docker push "$IMAGE"
```

## Let the caller override a value

Assign a default only when the variable is unset:

```sh
: "${ENV:=dev}"

deploy: ## deploy to $ENV, dev by default
  ./scripts/deploy.sh "$ENV"
```

```sh
spur deploy              # deploys to dev
ENV=prod spur deploy     # deploys to prod
```

## Load a `.env` file

```sh
if [ -f .env ]; then
  set -a
  . ./.env
  set +a
fi
```

`set -a` exports every variable the file assigns, so the tools a task
starts see them too.

## Turn on stricter shell options

```sh
set -u
```

From then on, every task stops on an unset variable. `set -e` is already
on.

## Keep the preamble fast

The preamble runs every time a task runs, and again for every task that a
task calls. Keep slow commands, such as a network call or a build, in a
task of their own and call it where needed
([How to call one task from another](chain-tasks.md)).

## Related

- [Spurfile reference: preamble](../reference/spurfile.md#preamble)
