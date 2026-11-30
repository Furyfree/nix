{ pkgs, ... }:

{
  boot = {
    loader.limine = {
      enable = true;
      maxGenerations = 10;
    };

    kernelPackages = pkgs.linuxPackages_latest;
    plymouth.enable = true;

    # systemd starts at most 5 mounts a second by default and then pauses a
    # full second; the boot mounts more than that at once.
    initrd.systemd.managerEnvironment.SYSTEMD_DEFAULT_MOUNT_RATE_LIMIT_BURST = "50";
  };
  systemd.managerEnvironment.SYSTEMD_DEFAULT_MOUNT_RATE_LIMIT_BURST = "50";

  # nix-workstation switch reads the firmware's boot list with it to find
  # Windows for Limine's menu (limine-windows.nix).
  environment.systemPackages = [ pkgs.efibootmgr ];

  console.keyMap = "dk";
  # console.keyMap = "us";
}
