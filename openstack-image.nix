inputs:

{
  lib,
  config,
  modulesPath,
  pkgs,
  ...
}:
{

  # Try to make the image as small as possible:
  documentation.enable = lib.mkForce false;

  # Use UEFI:
  openstack.efi = true;

  # Unfortunately we need to override the default image module to use
  # qcow2-compressed and to disable channel copying.
  system.build.openstackImage = lib.mkForce (
    import (modulesPath + "/../lib/make-disk-image.nix") {
      inherit lib config;
      inherit (config.image) baseName;
      copyChannel = false;
      format = "qcow2-compressed";
      additionalSpace = "1024M";
      partitionTableType = "efi";
      pkgs = import inputs.nixpkgs { inherit (pkgs.stdenv.hostPlatform) system; };
    }
  );
}
