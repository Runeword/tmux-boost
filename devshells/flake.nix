{
  description = "tmux-boost's development shell: the lefthook pre-commit hooks, the toolchain lint-go needs, and the check that gates the hooks' tracked config";

  # A flake of its own, apart from the package's, so the flakes that take
  # tmux-boost as an input (Runeword/terminal) never lock what only its
  # development needs: every input of the flake they reference lands in their
  # flake.lock, used or not. Entered by direnv (`use flake ./devshells` in
  # .envrc). It doesn't reference the package's flake at all: a relative
  # `path:..` input would carry its own copy of the parent's locked nixpkgs,
  # gone stale after every `nix flake update` up there, so this flake pins its
  # own.
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    # Renders the pre-commit hook config.
    lefthook.url = "github:Runeword/lefthook";
    lefthook.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    { nixpkgs, lefthook, ... }:
    let
      # The package's systems: nixpkgs-unstable no longer evaluates for
      # x86_64-darwin.
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs [
          "x86_64-linux"
          "aarch64-linux"
          "aarch64-darwin"
        ] (system: f nixpkgs.legacyPackages.${system});
      # Shared by the dev shell and the lefthook-config check, so the check
      # gates the very config the shell installs.
      mkLefthookShell = pkgs: import ./lefthook.nix { inherit pkgs lefthook; };
    in
    {
      # Entering the shell (via direnv) renders lefthook-generated.yml into the
      # repository and installs the git hooks. go for lint-go, which loads
      # packages through the project's own toolchain.
      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShell {
          inputsFrom = [ (mkLefthookShell pkgs) ];
          packages = [ pkgs.go ];
        };
      });

      checks = forAllSystems (
        pkgs:
        let
          lefthookStub = pkgs.writeText "lefthook-stub" ''
            extends:
              - lefthook-generated.yml
          '';
        in
        {
          # Both lefthook files run their jobs as the committer on every commit:
          # lefthook.yml must stay the stub, and the generated file must match
          # what ./lefthook.nix renders. This flake's source is the whole
          # repository (it is a subflake of its git tree), so ../ reaches the
          # root.
          lefthook-config = pkgs.runCommand "lefthook-config" { } ''
            cmp ${lefthookStub} ${../lefthook.yml}
            cmp ${(mkLefthookShell pkgs).lefthookConfig} ${../lefthook-generated.yml}
            touch $out
          '';
        }
      );
    };
}
