# read access to the private flake input (jollyroger182/nix-private), so
# ./rebuild works on the box itself
#
# Each box has its own key, added to the repo as a read-only deploy key:
#   sudo cat /etc/ssh/nix-private_ed25519.pub
#   gh repo deploy-key add <file> -R jollyroger182/nix-private -t <hostname>
# It is only offered to github.com, and only for root, which is who fetches
# inputs during `sudo nixos-rebuild`.
{ pkgs, ... }:

let
  key = "/etc/ssh/nix-private_ed25519";
in
{
  systemd.services.nix-private-deploy-key = {
    description = "Generate the nix-private deploy key";
    wantedBy = [ "multi-user.target" ];
    unitConfig.ConditionPathExists = "!${key}";
    serviceConfig.Type = "oneshot";
    script = ''
      ${pkgs.openssh}/bin/ssh-keygen -q -t ed25519 -N "" \
        -C "$(${pkgs.hostname}/bin/hostname) nix-private deploy key" -f ${key}
    '';
  };

  programs.ssh.extraConfig = ''
    Match host github.com localuser root
      IdentityFile ${key}
      IdentitiesOnly yes
  '';

  # from https://api.github.com/meta
  programs.ssh.knownHosts."github.com".publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOMqqnkVzrm0SdG6UOoqKLsabgH5C9okWi0dh2l9GKJl";
}
