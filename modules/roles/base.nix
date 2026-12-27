# Base: what every host gets
{ den, ... }:
{
  den.aspects.base.includes = with den.aspects; [
    # system
    locale
    nix-settings

    # shell
    fish
    bat
    bottom
    dust
    eza
    fastfetch
    fd
    fzf
    hyperfine
    jq
    ripgrep
    television
    yazi
    zellij
    zoxide

    # dev
    claude-code
    direnv
    ghq
    git
    github-cli
    just
    lazydocker
    lazygit
    neovim
    nh
    nix-index
    nix-ld
    podman
    ssh
    tree-sitter
    unzip
    vhs

    # lang
    cpp
    lua
    markdown
    nix
    nodejs
    python
    rust
  ];
}
