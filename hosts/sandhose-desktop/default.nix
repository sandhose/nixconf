{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:

{
  imports = [
    ../../profiles/base
    ../../profiles/common
    ../../profiles/nixos
    ../../profiles/nixos/lanzaboote.nix
    ../../profiles/nixos/credentialsd.nix
    ../../profiles/home-manager
    ../../users/sandhose/nixos-gui.nix
    ../../users/root/nixos.nix
    inputs.rex.nixosModules.default
  ];

  boot.initrd.availableKernelModules = [
    "xhci_pci"
    "ehci_pci"
    "nvme"
    "ahci"
    "usbhid"
    "usb_storage"
    "sd_mod"
  ];
  boot.initrd.kernelModules = [ "dm-snapshot" ];
  boot.kernelModules = [
    "kvm-amd" # "r8125"
  ];
  # boot.extraModulePackages = [ config.boot.kernelPackages.r8125 ];

  networking = {
    hostName = "sandhose-desktop";
    hostId = "f61bc842";
  };

  fileSystems."/" = {
    device = "/dev/disk/by-partlabel/root";
    fsType = "xfs";
  };

  fileSystems."/home" = {
    device = "rpool/safe/home";
    fsType = "zfs";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-partlabel/efi";
    fsType = "vfat";
  };

  swapDevices = [
    {
      device = "/swapfile";
      size = 32768;
    }
  ];

  # Rex login server, reachable on the tailnet through the host's own
  # tailscaled at https://sandhose-desktop.<tailnet>.ts.net:7297. It maps the
  # Tailscale identity to the local account and hands the connection over to
  # that account's personal server.
  services.rex.loginServer = {
    enable = true;
    accounts.sandhose.principals = [ "tailscale:quentingliech@gmail.com" ];
    tailscaleServe.enable = true;
  };
  # Keep the personal server running as a user service, so that sessions
  # survive without any client connected.
  home-manager.users.sandhose.services.rex.enable = true;
  # Keep the user service (and its sessions) alive while logged out; the login
  # server holds no login session open for it.
  users.users.sandhose.linger = true;

  powerManagement.cpuFreqGovernor = lib.mkDefault "schedutil";
}
