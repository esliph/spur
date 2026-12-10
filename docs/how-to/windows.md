# How to use spur on Windows

spur needs a POSIX shell. Use one of:

- Git Bash, which comes with Git for Windows;
- MSYS2;
- WSL;
- Cygwin.

Then install spur as on any Unix ([How to install spur](install.md)), from
that shell.

## Keep the runner's line endings LF

A runner checked out with CRLF line endings fails to start. In a repository
that vendors spur, add this line to `.gitattributes`:

```
spur text eol=lf
```

If the runner already has CRLF in your checkout, delete it and check it out
again after adding the line:

```sh
rm spur
git checkout -- spur
```

A Spurfile may use either line ending.

## Keep the runner's execute bit

Git on Windows does not record the execute bit from the filesystem. Before
committing a vendored runner, set it in the index:

```sh
git update-index --chmod=+x spur
```

## Related

- [How to vendor spur into a repository](vendor.md)
