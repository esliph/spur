# How to vendor spur into a repository

This guide commits the runner next to your Spurfile, so that anyone who
clones the repository, including a CI job or a container, can run the tasks
with nothing to install.

## Vendor the runner

1. From the root of the repository, download the runner pinned to a tag
   from the [tag list](https://github.com/esliph/spur/tags):

   ```sh
   curl -fsSL https://raw.githubusercontent.com/esliph/spur/v0.3.1/spur -o spur
   chmod +x spur
   ```

2. Keep its line endings LF on every checkout. Add this line to
   `.gitattributes`:

   ```
   spur text eol=lf
   ```

3. Commit it, with the execute bit:

   ```sh
   git add spur .gitattributes Spurfile
   git update-index --chmod=+x spur
   git commit -m "chore: vendor spur"
   ```

   `git update-index` records the execute bit where the filesystem does
   not, as on Windows. Elsewhere it changes nothing.

4. Run tasks through it:

   ```sh
   ./spur --list
   ./spur test
   ```

## Run it from a subdirectory

`./spur` is a path relative to the root. From a subdirectory, use the
relative path to the file, such as `../spur test`, or install spur for your
user as well ([How to install spur](install.md)): the installed `spur`
finds the same Spurfile by searching upwards.

Inside a task body, write `spur`, not `./spur`. It always runs the runner
file that started the task.

## Upgrade it

1. Download another tag over the file, as in step 1.
2. Run your checks, for example `./spur --check` and your test task.
3. Commit. The upgrade shows in review as a diff of the runner.

## Related

- [How to check a Spurfile in CI](check-in-ci.md)
- [Environment variables of a task](../reference/task-shell.md#environment-variables)
