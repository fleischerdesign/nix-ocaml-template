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
    let
      # Granular builder helper for consumer flakes (Way A)
      mkOCamlShell =
        {
          pkgs,
          extraPackages ? [ ],
          env ? { },
          shellHook ? "",
        }:
        let
          baseShell = pkgs.mkShell {
            packages =
              [
                pkgs.ocaml
                pkgs.dune_3
                pkgs.opam
                pkgs.ocamlPackages.ocaml-lsp
                pkgs.ocamlPackages.utop
              ]
              ++ extraPackages;
            shellHook = ''
              echo "Entering OCaml development environment..."
              echo "Tools: ocaml, dune, opam, ocaml-lsp, utop"
            '';
          };
        in
        baseShell.overrideAttrs (oldAttrs: {
          env = oldAttrs.env or { } // env;
          shellHook = (oldAttrs.shellHook or "") + "\n" + shellHook;
        });
    in
    {
      # Granular Library helper functions for consumer flakes
      lib = {
        inherit mkOCamlShell;
      };

      # Scaffolding templates for 'nix flake init' (Way B)
      templates = {
        default = {
          path = ./.;
          description = "A reproducible OCaml development environment with modern tooling";
        };
      };
    }
    // flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
        defaultShell = mkOCamlShell { inherit pkgs; };
      in
      {
        devShells = {
          default = defaultShell;
        };

        checks = {
          default = defaultShell;
        };

        apps = {
          default = flake-utils.lib.mkApp {
            drv = pkgs.writeShellScriptBin "ocaml-env-info" ''
              echo "=== OCaml Nix Development Environment ==="
              ${pkgs.ocaml}/bin/ocaml -version
            '';
          };
        };

        formatter = pkgs.nixfmt-rfc-style;
      }
    );
}
