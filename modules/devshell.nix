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
      };

      # `nix fmt`: format every Nix file in the repository with nixfmt
      formatter = pkgs.nixfmt-tree;

      devShells.default = pkgs.mkShell {
        shellHook = config.pre-commit.installationScript;
        buildInputs = config.pre-commit.settings.enabledPackages;
      };
    };
}
