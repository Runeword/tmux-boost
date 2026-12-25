# tmux-boost

Better panes, windows, sessions, search and copying for tmux, in one Go binary that uses only the standard library. tmux runs each step from a key, a hook or a popup.

| Command | What it does |
| --- | --- |
| `tmux-boost stack <step>` | Stacked panes: one pane of a column open, the others folded away under a list of their titles |
| `tmux-boost sessions renumber\|new\|pick` | Numbered sessions: closes the gaps in their numbers, opens one after the last, picks one in fzf |
| `tmux-boost windows pick\|shift` | Picks a window of any session in fzf, and opens one in a session that is full |
| `tmux-boost search` | A fuzzy search through the text of every pane, scrollback included, that goes to the line picked |
| `tmux-boost copy dedent\|open-url` | Copies without the indentation the lines share on screen, and opens the link under the copy-mode cursor |
| `tmux-boost glow plan\|kick\|now` | Plans the glow under the current window, which tmux draws |

It isn't a plugin. It was made for the tmux config of [Runeword/terminal](https://github.com/Runeword/terminal): its steps read and set options (`@…`) that config defines, one file per tool, in [`sources/.config/tmux/tools`](https://github.com/Runeword/terminal/tree/main/sources/.config/tmux/tools). Start from those to use it in a config of your own.

It runs `tmux`, `fzf` and, to open a link, `xdg-open` or macOS's `open`, each from its PATH.

This code was extracted from Runeword/terminal, where it was called tmux-tools, and which takes it as a flake input.

## Using it

```nix
inputs.tmux-boost.url = "github:Runeword/tmux-boost";
inputs.tmux-boost.inputs.nixpkgs.follows = "nixpkgs";
```

Put `packages.${system}.default` on the tmux server's PATH.

## Development

- `direnv allow` (or `nix develop ./devshells`) enters the dev shell, which installs the lefthook pre-commit hooks. The shell is a flake of its own, `devshells/flake.nix`, so the flakes that take this one as an input don't lock lefthook.
- `nix flake check` builds the package, which runs its `go test`.
- `nix flake check ./devshells` checks that `lefthook.yml` is still the stub and that `lefthook-generated.yml` matches what `devshells/lefthook.nix` renders.
- The checks against real tmux servers are terminal's, since they need its config. To run them on a checkout of this repository, in terminal: `nix build .#checks.x86_64-linux.tmux-stacks --override-input tmux-boost ~/tmux-boost`.
- A change reaches tmux once it is pushed and terminal runs `nix flake update tmux-boost`, which reads `main` from GitHub.
