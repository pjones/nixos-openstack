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
  };

  config = {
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

        system_info.default_user = {
          name = cfg.user;
          lock_passwd = true;
          groups = [ "wheel" ];
        };

        users = [
          "default"
          "root"
        ];
      };
    };
  };
}
