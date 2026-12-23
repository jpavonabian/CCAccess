{
  description = "CCAccess: contactos y calendario accesibles (CardDAV/CalDAV)";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = { self, nixpkgs }:
    let
      systems = [ "x86_64-linux" "aarch64-linux" ];
      forAll = f: nixpkgs.lib.genAttrs systems (s: f nixpkgs.legacyPackages.${s});
    in
    {
      packages = forAll (pkgs: rec {
        ccaccess = import ./default.nix { inherit pkgs; };
        default = ccaccess;
      });

      apps = forAll (pkgs: rec {
        ccaccess = { type = "app"; program = "${self.packages.${pkgs.system}.ccaccess}/bin/ccaccess"; };
        default = ccaccess;
      });

      devShells = forAll (pkgs: { default = import ./shell.nix { inherit pkgs; }; });

      overlays.default = final: _prev: { ccaccess = import ./default.nix { pkgs = final; }; };
    };
}
