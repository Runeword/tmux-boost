# tmux-boost for one nixpkgs; flake.nix calls this per system. Building it runs
# its go test.
{ pkgs }:
let
  inherit (pkgs) lib;
in
pkgs.buildGoModule {
  pname = "tmux-boost";
  version = "0.1.0";
  # The Go files and what their tests read, so that an edit to the docs, the
  # CI or the dev shell doesn't rebuild it.
  src = lib.fileset.toSource {
    root = ./.;
    fileset = lib.fileset.unions [
      ./go.mod
      ./testdata
      (lib.fileset.fileFilter (file: file.hasExt "go") ./.)
    ];
  };
  vendorHash = null;
  meta = {
    description = "Better panes, windows, sessions, search and copying for tmux";
    homepage = "https://github.com/Runeword/tmux-boost";
    license = lib.licenses.mit;
    mainProgram = "tmux-boost";
  };
}
