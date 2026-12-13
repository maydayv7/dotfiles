## Security & Hardening Settings ##
_: {
  flake.modules = {
    nixos.security = {lib, ...}: {
      config = {
        security = {
          protectKernelImage = true;

          # Sandbox
          # ! # https://discourse.nixos.org/t/apparmor-on-nixos-roadmap/57217
          apparmor.enable = false;
        };
        programs.firejail.enable = true;

        ## Hardening
        # Block Junk Sites
        networking.stevenblack = {
          enable = true;
          whitelist = ["analytics.google.com"];
        };

        boot = {
          # Kernel
          kernelParams = ["page_alloc.shuffle=1"];
          kernel.sysctl = {
            "fs.protected_fifos" = 2;
            "fs.protected_regular" = 2;
            "kernel.kptr_restrict" = lib.mkOverride 500 2;
            "kernel.sysrq" = 176;
            "kernel.yama.ptrace_scope" = lib.mkOverride 500 1;

            # Network
            "net.core.bpf_jit_harden" = 2;
            "net.core.default_qdisc" = "cake";
            "net.ipv4.conf.all.accept_redirects" = false;
            "net.ipv4.conf.all.accept_source_route" = 0;
            "net.ipv4.conf.all.send_redirects" = false;
            "net.ipv4.conf.default.accept_redirects" = false;
            "net.ipv4.conf.default.log_martians" = true;
            "net.ipv4.conf.default.send_redirects" = false;
            "net.ipv4.icmp_echo_ignore_broadcasts" = true;
            "net.ipv4.icmp_ignore_bogus_error_responses" = 1;
            "net.ipv4.tcp_congestion_control" = "bbr";
            "net.ipv4.tcp_rfc1337" = 1;
            "net.ipv6.conf.all.accept_redirects" = false;
            "net.ipv6.conf.all.accept_source_route" = 0;
            "net.ipv6.conf.default.accept_redirects" = false;
          };

          # Secure Modules
          kernelModules = ["tcp_bbr"];

          # Old & Obscure Modules
          blacklistedKernelModules = [
            # Network Protocols
            "ax25"
            "netrom"
            "rose"

            # Filesystems
            "adfs"
            "affs"
            "befs"
            "bfs"
            "cramfs"
            "efs"
            "erofs"
            "exofs"
            "f2fs"
            "freevxfs"
            "hfs"
            "hpfs"
            "jfs"
            "minix"
            "nilfs2"
            "omfs"
            "qnx4"
            "qnx6"
            "sysv"
            "ufs"
          ];
        };
      };
    };

    # Browser Sandbox
    homeManager.security = _: {imports = [./_browser.nix];};
  };
}
