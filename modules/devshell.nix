# Development tooling: pre-commit hooks, formatter and dev shell
{ inputs, ... }:
{
  imports = [ inputs.git-hooks.flakeModule ];

  flake-file.inputs.git-hooks = {
    url = "github:cachix/git-hooks.nix";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem =
    { config, pkgs, ... }:
    {
      # Format + lint Nix on every commit. `nix develop` once per machine
      # installs the git pre-commit hook; `nix flake check` runs the same checks.
      pre-commit.settings.hooks = {
        nixfmt.enable = true;
        statix.enable = true;
        deadnix.enable = true;

        # Regenerate flake.nix from the flake-file options; like a formatter,
        # the commit fails when that changes it (stage flake.nix and retry)
        flake-file = {
          enable = true;
          name = "flake-file";
          entry = "nix run .#write-flake";
          files = "\\.nix$";
          pass_filenames = false;
        };
      };

      # `nix flake check` runs the hooks except flake-file, whose job its own
      # check-flake-file does
      # (git-hooks' own check would run it in the build sandbox, where nix
      # cannot run)
      pre-commit.check.enable = false;
      checks.pre-commit = config.pre-commit.settings.run.overrideAttrs { SKIP = "flake-file"; };

      # `nix fmt`: format every Nix file in the repository with nixfmt
      formatter = pkgs.nixfmt-tree;

      devShells.default = pkgs.mkShell {
        shellHook = config.pre-commit.installationScript;
        buildInputs = config.pre-commit.settings.enabledPackages;
      };
    };
}
