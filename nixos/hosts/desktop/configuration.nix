# MSI Z690 desktop: Intel integrated graphics plus an NVIDIA RTX 3080, which
# drives both monitors. The installer writes ./local with the detected
# hardware and the chosen account; nswitch adds Windows to the boot menu.
{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ../../default.nix
    ../../gaming.nix
    ../../local-ai.nix
    ../../dtu-eduroam.nix
    ../../secure-boot.nix
    # SSH server: uncomment while this host needs remote access.
    # ../../ssh.nix
    ./local/hardware-configuration.nix
  ];

  networking.hostName = "desktop";

  hardware = {
    # Intel integrated graphics: VA-API video encoding and decoding.
    graphics.extraPackages = [ pkgs.intel-media-driver ];
    # NVIDIA graphics with the open kernel modules, which NVIDIA recommends
    # from the RTX 20 series on. The module also adds the VA-API video driver.
    nvidia = {
      open = true;
      modesetting.enable = true;
      # Keep video memory across suspend and hibernation.
      powerManagement.enable = true;
      package = config.boot.kernelPackages.nvidiaPackages.stable;
      # Its X11 settings app does little on Wayland.
      nvidiaSettings = false;
    };
  };
  services.xserver.videoDrivers = [ "nvidia" ];

  nixpkgs = {
    # btop finds the driver's GPU library only when built with CUDA support.
    overlays = [ (_: prev: { btop = prev.btop.override { cudaSupport = true; }; }) ];
    config = {
      # The driver, the CUDA parts btop and llama.cpp build on, and the Android
      # SDK below.
      allowUnfreePackages = [
        "nvidia-x11"
        "cccl"
        "cuda_crt"
        "cuda_cudart"
        "cuda_nvcc"
        "cuda_nvrtc"
        "libcublas"
        "libnvvm"
        "cuda_nvml_dev"
        "android-sdk-cmdline-tools"
        "android-sdk-emulator"
        "android-sdk-platform-tools"
        "android-sdk-platforms"
        "android-sdk-system-image-37.0-google_apis-x86_64"
        # nixpkgs checks each of them under its short name too.
        "cmdline-tools"
        "emulator"
        "platform-tools"
        "platforms"
        "system-image-37.0-google_apis-x86_64"
      ];
      # Google's licence for the Android SDK.
      android_sdk.accept_license = true;
    };
  };

  # A virtual Android phone for T3 Code's Devices panel, with the SDK where
  # T3 Code looks for it. The phone itself is made once with avdmanager.
  home-manager.sharedModules = [
    {
      home.file."Android/Sdk".source =
        let
          sdk = pkgs.androidenv.composeAndroidPackages {
            platformVersions = [ "37.0" ];
            includeEmulator = true;
            includeSystemImages = true;
            systemImageTypes = [ "google_apis" ];
            abiVersions = [ "x86_64" ];
            # Only for building apps, which a project's dev shell does.
            toolsVersion = null;
            buildToolsVersions = [ ];
            includeCmake = false;
          };
          # T3 Code looks for avdmanager under latest; nixpkgs names that folder
          # after its version.
          withLatest = pkgs.symlinkJoin {
            name = "androidsdk-latest";
            paths = [ sdk.androidsdk ];
            postBuild = "cd $out/libexec/android-sdk/cmdline-tools && ln -s * latest";
          };
        in
        "${withLatest}/libexec/android-sdk";
    }
  ];

  # The NixOS CUDA team's cache has llama.cpp and btop built with CUDA for
  # nixpkgs' default GPU list; setting cudaCapabilities misses it and builds
  # locally.
  nix.settings = {
    substituters = [ "https://cache.nixos-cuda.org" ];
    trusted-public-keys = [ "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=" ];
  };

  # The RTX 3080 runs Whisper's recommended large model; others keep small.
  systemd.user.services.voxtype.scriptArgs = "large-v3-turbo";

  services.llama-cpp.package = pkgs.llama-cpp-cuda;

  # Both monitors hang on the NVIDIA card. With an Intel driver in the early
  # boot image, Plymouth binds the unused iGPU and the unlock prompt is
  # invisible; without one it draws on the firmware framebuffer. i915 and xe
  # still load after unlock.
  assertions = [
    {
      assertion =
        !lib.any (
          m:
          lib.elem m [
            "i915"
            "xe"
          ]
        ) (config.boot.initrd.kernelModules ++ config.boot.initrd.availableKernelModules);
      message = "desktop: keep i915 and xe out of the initrd so the unlock prompt shows on the NVIDIA monitor.";
    }
  ];

  system.stateVersion = "26.11";
}
