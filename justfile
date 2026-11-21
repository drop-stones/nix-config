set shell := ["fish", "-c"]

# nh builds as the current user (substitution goes through the nix-daemon,
# which has its own proxy on work machines) and elevates only to activate.
# It picks the nixosConfigurations entry matching the hostname (see
# hosts/*/hostname.nix). nix-darwin has no nh module, so darwin keeps
# darwin-rebuild.
switch_cmd := if os() == "macos" { "darwin-rebuild switch --flake .#darwin" } else { "nh os switch ." }

# Interactive recipe picker (default).
_default:
    @just --choose

# Place the age private key from 1Password to /etc/age/keys.txt.
setup-age-key profile="work":
    op read "op://Private/age-{{profile}}/password" \
      | sudo install -D -m 0400 -o root -g root /dev/stdin /etc/age/keys.txt
    @echo "Placed /etc/age/keys.txt for profile '{{profile}}'"

# Rebuild and switch system configuration. Extra args go to the command,
# e.g. `just switch --hostname nixos-wsl` before the hostname matches.
switch *args:
    {{switch_cmd}} {{args}}

# Update flake inputs. Pass an input name to update only that one.
update input="":
    nix flake update {{input}}

# Collect garbage now (on NixOS/WSL this also runs periodically via
# programs.nh.clean). nh keeps the last 5 generations and anything from the
# last <days> days; darwin has no nh, so it only deletes by age.
gc days="14":
    {{ if os() == "macos" { "sudo nix-collect-garbage --delete-older-than " + days + "d; and nix-collect-garbage --delete-older-than " + days + "d" } else { "nh clean all --keep 5 --keep-since " + days + "d" } }}

# Format all Nix files with nixfmt.
fmt:
    fd -e nix -x nixfmt

# Run nix flake check.
check:
    nix flake check
