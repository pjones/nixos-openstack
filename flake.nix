{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-26.11/nixexprs.tar.zst";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } (
      { self, ... }: {
        systems = [
          "x86_64-linux"
        ];

        # Include this in your normal `imports`:
        flake.nixosModules.openstack = { modulesPath, ... }: {
          imports = [
            (modulesPath + "/virtualisation/openstack-config.nix")
            ./configuration.nix
          ];
        };

        # A module for creating bootable images:
        flake.nixosModules.image = import ./openstack-image.nix inputs;

        # This is for building the example OpenStack image:
        flake.nixosConfigurations.image = inputs.nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            { system.stateVersion = "26.11"; }
            self.nixosModules.image
            self.nixosModules.openstack
          ];
        };

        perSystem =
          { system, ... }:
          {
            # Example of how you can build the OpenStack image from
            # your own configuration, or if you want to use this base
            # module.
            packages.image = self.nixosConfigurations.image.config.system.build.images.openstack;

            # Allows a simple `nix build`:
            packages.default = self.packages.${system}.image;
          };
      }
    );
}
