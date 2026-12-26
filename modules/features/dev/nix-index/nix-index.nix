# nix-index: find the nixpkgs package that provides a file or command
# (nix-locate, fish command-not-found), with the prebuilt weekly database
# from nix-index-database. comma (`, cmd`) runs a command without installing it.
{ inputs, ... }:
{
  flake-file.inputs.nix-index-database = {
    url = "github:nix-community/nix-index-database";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.nix-index.homeManager = {
    imports = [ inputs.nix-index-database.homeModules.nix-index ];

    programs.nix-index.enable = true;
    programs.nix-index-database.comma.enable = true;

    # pick among several packages with fzf (and its FZF_DEFAULT_OPTS) instead of fzy
    home.sessionVariables.COMMA_PICKER = "fzf";
  };
}
