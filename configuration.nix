{
  config,
  lib,
  ...
}:

let
  cfg = config.nixos-openstack;
in
{
  options.nixos-openstack = {
    user = lib.mkOption {
      type = lib.types.str;
      default = "nixos";
      description = "The default user account";
    };

    small = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Try to make the image as small as possible";
    };
  };

  config = lib.mkMerge [
    {
      openstack.efi = true;
      services.qemuGuest.enable = true;

      users.users.${cfg.user} = {
        isNormalUser = true;
        extraGroups = [ "wheel" ];
      };

      systemd.network.enable = true;
      services.resolved.settings.Resolve.DNSSEC = true;
      networking.useDHCP = false;
      networking.dhcpcd.enable = false;

      services.cloud-init = {
        enable = true;
        network.enable = true;

        settings = {
          output.all = "> /var/log/cloud-init-output.log";
          manage_etc_hosts = false;

          system_info.default_user = lib.mkDefault {
            name = cfg.user;
            lock_passwd = true;
            groups = [ "wheel" ];
          };

          users = lib.mkOverride 900 [
            "default"
            "root"
          ];
        };
      };
    }

    (lib.mkIf cfg.small {
      documentation.enable = lib.mkForce false;
    })

    (lib.mkIf config.security.sudo.enable {
      # User has no password.
      security.sudo.wheelNeedsPassword = lib.mkDefault false;
    })

    (lib.mkIf config.security.run0.enable {
      # User has no password.
      security.run0.wheelNeedsPassword = lib.mkDefault false;
    })
  ];
}
