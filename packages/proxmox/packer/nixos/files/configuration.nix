{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    <nixpkgs/nixos/modules/profiles/qemu-guest.nix>
  ];

  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/vda";

  networking.hostName = "<< nixos.vm_name >>";
  time.timeZone = "<< timezone >>";

  services.openssh.enable = true;
  services.qemuGuest.enable = true;
  boot.growPartition = true;

  <## Administrator on the installed guest. Packer connects to the live ISO as nixos. ##>
  users.users.<< nixos.admin_username | default('nixos') >> = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
  };

  security.sudo.wheelNeedsPassword = false;
  system.stateVersion = "24.11";
}
