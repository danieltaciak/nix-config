# nix — daniel's NixOS laptop config

Flake-based NixOS configuration for a daily-use laptop:
**Hyprland + Serpantinum** (Quickshell desktop shell), Home Manager for user config.

- Host: `laptop` (AMD iGPU, HiDPI, de layout, Europe/Berlin)
- Extras: TLP power management, Bluetooth, greetd/tuigreet login

## Layout

```
├── flake.nix                        # flake inputs (nixpkgs, home-manager, serpantinum)
├── hosts/laptop/
│   ├── configuration.nix            # system config
│   └── hardware-configuration.nix   # STUB — regenerate on the target machine
└── home/daniel.nix                  # Home Manager config (Hyprland + Serpantinum)
```

## First install (from the NixOS VM)

1. Boot the NixOS minimal ISO in the VM, partition, mount at `/mnt`.
2. `nixos-generate-config --root /mnt`
3. Clone this repo into `/mnt/etc/nixos/nix-config` (or copy `hosts/` + `home/` + `flake.nix`)
4. Replace the stub `hardware-configuration.nix` with the generated one.
5. `nixos-install --flake /mnt/etc/nixos/nix-config#laptop`
   (run `nix flake lock` first inside the mounted tree if `flake.lock` is missing)
6. Reboot, log in as `daniel`.

## Daily use

```bash
sudo nixos-rebuild switch --flake ~/repos/nix#laptop
home-manager switch --flake ~/repos/nix#laptop   # if using standalone HM; here HM is a NixOS module, so the rebuild above covers it
```

## TODO

- [ ] Set real git email in `home/daniel.nix`
- [ ] Adjust `boot.loader.grub.device` / switch to systemd-boot for UEFI
- [ ] Verify Serpantinum entry point under `~/.config/quickshell/serpantinum`
- [ ] Add `flake.lock` (run `nix flake lock` on a machine with nix)
