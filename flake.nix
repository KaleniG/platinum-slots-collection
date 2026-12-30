{
  description = "Platinum Slots Collection, an Android game, on a PC with keyboard, mouse or gamepad";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      packages.${system} = rec {
        platinum-slots-collection = pkgs.callPackage ./package.nix { };
        default = platinum-slots-collection;
      };

      overlays.default = final: _prev: {
        platinum-slots-collection = final.callPackage ./package.nix { };
      };

      # programs.platinum-slots-collection.enable = true;
      nixosModules.default = import ./nix/module.nix [ "environment" "systemPackages" ];
      homeManagerModules.default = import ./nix/module.nix [ "home" "packages" ];

      checks.${system} = {
        build = self.packages.${system}.default;
        shellcheck = pkgs.runCommand "shellcheck" { } ''
          ${pkgs.shellcheck}/bin/shellcheck ${./platinum-slots-collection} ${./make-zip} ${./android/build.sh}
          touch $out
        '';
      };
    };
}
