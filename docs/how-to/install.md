# How to install spur

This guide puts `spur` on your `PATH`, so you can type `spur` in any
project. To ship spur inside a repository instead, see
[How to vendor spur into a repository](vendor.md).

## Install

1. Download the runner into a directory on your `PATH` and make it
   executable:

   ```sh
   curl -fsSL https://raw.githubusercontent.com/esliph/spur/master/spur \
     -o ~/.local/bin/spur && chmod +x ~/.local/bin/spur
   ```

   `master` is the latest release. For a specific version, replace `master`
   with a tag from the [tag list](https://github.com/esliph/spur/tags), such
   as `v0.3.1`. [CHANGELOG.md](../../CHANGELOG.md) lists what each version
   changed.

2. If `~/.local/bin` is not on your `PATH`, add this line to your shell's
   startup file (`~/.bashrc`, `~/.zshrc` or `~/.profile`) and open a new
   shell:

   ```sh
   export PATH="$HOME/.local/bin:$PATH"
   ```

3. Check the install:

   ```sh
   spur -v
   ```

   It prints `spur` and the version you downloaded.

## Upgrade

Run step 1 again. To move to a specific version, use its tag in the URL.

## Uninstall

Delete the file:

```sh
rm ~/.local/bin/spur
```

spur writes nothing else to disk.

## Related

- [How to use spur on Windows](windows.md)
- [How to set up shell completion](shell-completion.md)
