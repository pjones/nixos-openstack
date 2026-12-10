# NixOS on OpenStack

A base NixOS configuration for running on OpenStack with `cloud-init`.

Inspired by [this project][cloudnull], yet greatly simplified (most of that configuration is already in NixOS).

## Using this Flake

TBD

## Building an Image

Building an image from your flake's `nixosConfigurations` is very simple.  For example, if you have the following in your `flake.nix`:

```nix
{
  nixosConfigurations.HOST {
    modules = [
      self.inputs.nixos-openstack.nixosModules.openstack
      # ...
    ];
  };
}
```

You can build an OpenStack image using the following command:

```sh
nix build .#nixosConfigurations.HOST.config.system.build.images.openstack
```

## Required Metadata

When creating a new image in the OpenStack GUI you will also need to set the following metadata:

|                         Key | Value                                               |
|----------------------------:|:----------------------------------------------------|
|             `hw_scsi_model` | `virtio-scsi`                                       |
|               `hw_disk_bus` | `scsi`                                              |
| `hw_vif_multiqueue_enabled` | `true`                                              |
|       `hw_qemu_guest_agent` | `yes`                                               |
|           `hypervisor_type` | `kvm`                                               |
|          `img_config_drive` | `optional`                                          |
|           `hw_machine_type` | `q35`                                               |
|          `hw_firmware_type` | `uefi`                                              |
|        `os_require_quiesce` | `yes`                                               |
|                   `os_type` | `linux`                                             |
|             `os_admin_user` | `nixos` (see `nixos-openstack.user`) |
|                 `os_distro` | `nixos`                                             |


[cloudnull]: https://github.com/cloudnull/nixos-openstack
