# wslexe: Windows executables under Linux command names
# (https://github.com/drop-stones/wslexe)
{ inputs, ... }:
{
  flake-file.inputs.wslexe = {
    url = "github:drop-stones/wslexe";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.home-manager.follows = "home-manager";
  };

  den.aspects.wsl.homeManager = {
    imports = [ inputs.wslexe.homeModules.default ];

    programs.wslexe = {
      # Windows exe under /mnt/[a-z]/ (fast on Windows drives), Linux elsewhere
      onWindowsFs = [
        "eza"
        "fd"
        "git"
        "lazygit"
        "nvim"
        "rg"
      ];

      # Always the Windows exe. This configuration uses bare names; `.exe`
      # names are only for programs that call them so: xdg-open
      # (explorer.exe, rundll32.exe) and Claude Code (powershell.exe).
      always = [
        "btm"
        "cmd"
        "explorer.exe"
        "op"
        "op-ssh-sign-wsl"
        "powershell.exe"
        "pwsh"
        "rundll32.exe"
        "wsl"
      ];

      options = {
        fd.extraWindowsArgs = [ "--path-separator=/" ];
        rg.readsStdinWhenPiped = true;
        # Programs such as yazi pass absolute Linux paths to $EDITOR
        nvim.convertPaths = true;
        # It returns an error even on success, which xdg-open would pass on
        "explorer.exe".ignoreExitStatus = true;
      };
    };
  };
}
