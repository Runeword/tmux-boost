# CLAUDE.md

Guidance for Claude Code in this repository. `README.md` says what the tools are and how terminal takes them; `main.go`'s header lists the subcommands, and each tool's own file its steps.

- **Every change ships with its test, and `nix flake check` must pass.** It runs `go test`: a table-driven case, written with stdlib `testing`, beside the file it tests. `testdata/` holds the tmux calls the stacks' steps must make and the headers they must draw, as the shell scripts they replaced did. A change to the dev shell or the lefthook config must also pass `nix flake check ./devshells`.
- **What only a real tmux shows is tested in Runeword/terminal**, whose config runs these steps: its `tmux` and `tmux-*` checks, run on this checkout with `--override-input tmux-boost ~/tmux-boost` (README, Development). Run them for a change to what a step asks of tmux, not only for one to its Go.
- **A step prints nothing but what it is for, and exits 0** whatever it did: tmux's `run-shell` shows output or a non-zero exit over the pane. `copy dedent` alone exits 1, when nothing was copied, which its binding reports.
- **The config and the tools change together.** A step reads options that terminal's `sources/.config/tmux/tools/*.conf` define, and those files name the steps. terminal pins this repository in its `flake.lock`, so push here first, then update the input there in the commit that needs it.
- **No dependency beyond the standard library**: `vendorHash` is `null`.
