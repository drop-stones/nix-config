_: {
  # nix-ld: run unpatched, dynamically linked binaries built for generic
  # Linux, e.g. what Neovim's Mason downloads (codelldb has no Nix-provided
  # replacement on PATH, so nvim-dap needs it)
  programs.nix-ld.enable = true;
}
