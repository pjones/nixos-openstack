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

When creating a new image in the OpenStack GUI you will also need to set the appropriate metadata.  Use the settings from the `metadata.yml` file in this repository.

[cloudnull]: https://github.com/cloudnull/nixos-openstack
