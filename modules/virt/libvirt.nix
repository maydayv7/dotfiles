## Libvirt Settings ##
{inputs, ...}: {
  flake.modules = {
    nixos.libvirt = {
      config,
      pkgs,
      ...
    }: let
      inherit (config.hardware.cpu) model;
    in {
      imports = [inputs.nixvirt.nixosModules.default];

      # Environment Setup
      environment.persist.directories = ["/var/lib/libvirt"];
      boot = {
        kernelModules = ["kvm-${model}"];
        extraModprobeConfig = "options kvm_${model} nested=1";
      };

      virtualisation = {
        kvmgt.enable = true;
        spiceUSBRedirection.enable = true;

        libvirt = {
          enable = true;
          package = pkgs.libvirt;
        };

        libvirtd = {
          onBoot = "ignore";
          onShutdown = "shutdown";
          qemu = {
            package = pkgs.qemu_kvm;
            runAsRoot = false;
            swtpm.enable = true;
            vhostUserPackages = [pkgs.virtiofsd];
          };
        };
      };

      # VM Utilities
      programs.virt-manager.enable = true;
      environment.systemPackages = [pkgs.libguestfs];
    };

    homeManager.libvirt = _: {
      home.persist.directories = [
        ".config/libvirt"
        ".local/share/libvirt"
        ".local/share/images"
      ];
    };
  };
}
