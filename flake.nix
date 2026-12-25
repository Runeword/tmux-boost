{
  description = "Better panes, windows, sessions, search and copying for tmux, in one Go binary";

  # nixpkgs is the only input: every input here lands in the flake.lock of each
  # flake that takes this one, used or not, so the development shell and its
  # lefthook input live in a flake of their own (devshells/flake.nix).
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      # nixpkgs-unstable no longer evaluates for x86_64-darwin.
      forAllSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
    in
    {
      packages = forAllSystems (system: {
        default = import ./default.nix { pkgs = nixpkgs.legacyPackages.${system}; };
      });

      # The package: building it runs its go test.
      checks = forAllSystems (system: {
        tmux-boost = self.packages.${system}.default;
      });
    };
}
