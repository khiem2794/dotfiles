{
  inputs.nixpkgs.url = "nixpkgs/nixos-26.05";

  outputs = { nixpkgs, ... }:
    let pkgs = nixpkgs.legacyPackages.x86_64-linux;
    in {
      devShells.x86_64-linux.default = pkgs.mkShellNoCC {
        packages = with pkgs; [ curl nodejs ];
      };
    };
}
