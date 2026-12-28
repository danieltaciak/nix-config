# STUB — placeholder so the flake evaluates before the first install.
#
# On the target machine/VM, generate the real one with:
#   nixos-generate-config --root /mnt        (during install)
# or on a running system:
#   sudo nixos-generate-config
# then replace this file with the generated /etc/nixos/hardware-configuration.nix.

{ lib, ... }:

{
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
