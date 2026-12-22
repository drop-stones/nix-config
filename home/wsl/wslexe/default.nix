{
  imports = [ ./module.nix ];

  programs.wslexe = {
    # Windows exe under /mnt/[a-z]/ (fast on Windows drives), Linux elsewhere
    onWindowsFs = [
      "bat"
      "eza"
      "fd"
      "git"
      "lazygit"
      "nvim"
      "rg"
    ];

    # Always the Windows exe. `.exe` names are what other tools call
    # (Claude Code, xdg-open, git's ssh signer); bare names are for typing.
    always = [
      "btm"
      "cmd.exe"
      "explorer"
      "explorer.exe"
      "op"
      "op-ssh-sign-wsl.exe"
      "powershell.exe"
      "pwsh"
      "pwsh.exe"
      "rundll32.exe"
      "wsl"
    ];

    options = {
      fd.extraWindowsArgs = [ "--path-separator=/" ];
      rg.readsStdinWhenPiped = true;
    };
  };
}
