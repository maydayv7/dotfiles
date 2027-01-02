## Windows VM
# ? # Run 'virsh -c qemu:///system start windows'
{config, ...}: let
  inherit (config.flake.files.path) files;
in {
  nixos = {
    config,
    pkgs,
    ...
  }: let
    vfio = !config.virt.vfio.setup;
    conf-vfio =
      pkgs.runCommand "windows.xml" {
        inherit files;
        nativeBuildInputs = [pkgs.xmlstarlet];
      } ''
        xmlstarlet ed \
          -u '/domain/os/loader | /domain/os/nvram' -x 'normalize-space(.)' \
          -u '//@dir[.="@files"]' -v "$files" \
          ${./windows.xml} >"$out"
      '';

    conf-desktop =
      pkgs.runCommand "windows-desktop.xml" {
        nativeBuildInputs = [pkgs.xmlstarlet];
      } ''
        xmlstarlet ed -N qemu='http://libvirt.org/schemas/domain/qemu/1.0' \
          -d '/domain/memoryBacking/hugepages' \
          -s '/domain/memoryBacking' -t elem -n source -v "" \
          -i '/domain/memoryBacking/source' -t attr -n type -v memfd \
          -d '/domain/cputune' \
          -d "/domain/devices/hostdev[@type='pci']" \
          -s "/domain/devices/graphics[@type='spice']" -t elem -n mouse -v "" \
          -i "/domain/devices/graphics[@type='spice']/mouse" -t attr -n mode -v server \
          -d '/domain/qemu:commandline' \
          ${conf-vfio} >"$out"
      '';
  in {
    disko.devices.zpool.fspool.datasets = {
      "vm" = {
        type = "zfs_fs";
        options = {
          canmount = "off";
          mountpoint = "none";
        };
      };
      "vm/windows" = {
        type = "zfs_volume";
        size = "256G";
        options = {
          volblocksize = "16k";
          refreservation = "none";
        };
      };
    };

    virtualisation.libvirt.connections."qemu:///system" = {
      networks = [
        {
          definition = ./default.xml;
          active = true;
        }
      ];

      domains = [
        {
          definition =
            if vfio
            then conf-vfio
            else conf-desktop;
          restart = false;
        }
      ];
    };
  };
}
