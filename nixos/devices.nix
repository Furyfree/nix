# Browser access to NuPhy and Wooting keyboard settings, and external monitor
# brightness through ddcutil.
{ pkgs, ... }:

{
  environment.systemPackages = [ pkgs.ddcutil ];

  # Loads i2c-dev and creates the i2c group that ddcutil's rules use.
  hardware.i2c.enable = true;

  # uaccess must sort before systemd's 73-seat-late.rules, so these keep their
  # 70- names instead of NixOS's 99-local.rules. Replug keyboards after a rebuild.
  services.udev.packages = [
    # Monitor control for the logged-in user; sorts before 73-seat-late.
    pkgs.ddcutil
    (pkgs.writeTextDir "lib/udev/rules.d/70-nuphy.rules" ''
      # NuPhy IO over WebHID: grant the logged-in user the settings channel only.
      # ATTRS must match one parent, so use IDs from 60-persistent-hidraw.rules.
      KERNEL=="hidraw*", ENV{ID_VENDOR_ID}=="19f5", ENV{ID_USB_INTERFACE_NUM}=="03", TAG+="uaccess"
      # NuPhy firmware updater mode.
      KERNEL=="hidraw*", ATTRS{idVendor}=="19f5", ATTRS{idProduct}=="0722", TAG+="uaccess"
    '')
    (pkgs.writeTextDir "lib/udev/rules.d/70-wooting.rules" ''
      # Wootility over WebHID/WebUSB: Wooting's generic rules, for the logged-in user.
      # https://help.wooting.io/article/147-configuring-device-access-for-wootility-under-linux-udev-rules
      SUBSYSTEM=="hidraw", ATTRS{idVendor}=="31e3", MODE:="0660", GROUP="input", TAG+="uaccess"
      SUBSYSTEM=="usb", ATTRS{idVendor}=="31e3", MODE:="0660", GROUP="input", TAG+="uaccess"
    '')
  ];
}
