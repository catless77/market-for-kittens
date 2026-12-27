{
  description = "Reproducible IT mentoring market research";

  inputs.nixpkgs.url =
    "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { self, nixpkgs }:
    {
      devShells = nixpkgs.lib.genAttrs [
        "aarch64-darwin"
        "x86_64-darwin"
        "x86_64-linux"
        "aarch64-linux"
      ] (system:
        let
          pkgs = import nixpkgs { inherit system; };
        in {
          default = pkgs.mkShell {
            packages = with pkgs; [
              R
              git
              gnumake
              ruby
            ];
          };
        }
      );
    };
}
