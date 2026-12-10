# How to set up shell completion

Each snippet completes task names for the first word after `spur`, and file
names after that. It calls the `spur` on your `PATH`
([How to install spur](install.md)), so it completes the tasks of the
Spurfile that spur finds from the current directory.

## bash

Add to `~/.bashrc`:

```bash
_spur() { [ "$COMP_CWORD" -eq 1 ] && COMPREPLY=($(compgen -W "$(spur --names 2>/dev/null)" -- "$2")); }
complete -o default -F _spur spur
```

## zsh

Add to `~/.zshrc`, after `compinit`:

```zsh
_spur() { if (( CURRENT == 2 )); then compadd -- ${(f)"$(spur --names 2>/dev/null)"}; else _files; fi }
compdef _spur spur
```

## fish

Save as `~/.config/fish/completions/spur.fish`:

```fish
complete -c spur -f -n __fish_is_first_arg -a '(spur --names 2>/dev/null)'
```

## Write your own

`spur --names` prints the task names, one per line, and nothing else. It
prints nothing when the Spurfile has no tasks, and sends errors to stderr.

## Related

- [Command-line reference: `--names`](../reference/command-line.md#--names)
