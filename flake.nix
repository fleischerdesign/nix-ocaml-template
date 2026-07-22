{
  description = "A reproducible OCaml development environment with modern tooling.";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      self,
      nixpkgs,
      flake-utils,
    }:
    {
      templates.default = {
        path = ./.;
        description = "A reproducible OCaml development environment with modern tooling";
      };
    }
    // flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.ocaml
            pkgs.dune_3
            pkgs.ocamlPackages.findlib
            pkgs.ocamlPackages.utop
            pkgs.ocamlPackages.ocaml-lsp
            pkgs.ocamlPackages.ocamlformat
          ];
          shellHook = ''
            echo "Entering OCaml development environment..."
            echo "Tools: ocaml, dune, utop, ocaml-lsp, ocamlformat"
            echo "Run 'dune exec bin/main.exe' to run the app"
          '';
        };

        formatter = pkgs.nixfmt-rfc-style;
      }
    );
}
