# lax - HostPapa KVM VPS in Los Angeles (x86_64, 4 vCPU / 4 GB)
{ ... }:

{
  imports = [
    ./disk-config.nix
    ./hardware-configuration.nix

    ../../modules/shared/nix.nix
    ../../modules/shared/overlays.nix
    ../../modules/shared/packages.nix
    ../../modules/shared/ssh.nix
    ../../modules/home

    ../../modules/nixos/private-input.nix
    ../../modules/nixos/sudo.nix
    ../../modules/nixos/tailscale.nix
    ../../modules/nixos/user.nix
  ];

  networking.hostName = "lax";

  # Installed with nixos-anywhere; disko lays out the disk and points grub at
  # the BIOS boot partition. The VM boots with SeaBIOS, there is no EFI.
  boot.loader.grub.enable = true;

  # The static network config lives in the private input
  # (private.nixosModules.lax), along with the services on this box.

  # Public box that gets thousands of password guesses a day; keys only.
  services.openssh.settings = {
    PasswordAuthentication = false;
    KbdInteractiveAuthentication = false;
    PermitRootLogin = "no";
  };

  boot.tmp.cleanOnBoot = true;
  zramSwap.enable = true;

  # Same meaning as system.stateVersion but tracked separately by
  # home-manager, and different per machine. Set once, then leave it alone.
  home-manager.users.jolly.home.stateVersion = "26.11";

  # First NixOS version installed on this machine. Never change it.
  system.stateVersion = "26.11";
}
