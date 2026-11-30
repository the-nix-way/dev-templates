{
  description = "Ready-made templates for easily creating flake-driven environments";

  inputs = {
    nixpkgs.url = "https://flakehub.com/f/DeterminateSystems/nixpkgs-weekly/0.1";

    # Inputs supplied to the templates when running checks
    templates-nixpkgs.url = "https://flakehub.com/f/NixOS/nixpkgs/0.1";
    templates-fenix = {
      url = "https://flakehub.com/f/nix-community/fenix/0.1";
      inputs.nixpkgs.follows = "templates-nixpkgs";
    };
  };

  outputs =
    inputs:

    let
      inherit (inputs.nixpkgs) lib;

      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forEachSupportedSystem =
        f:
        inputs.nixpkgs.lib.genAttrs supportedSystems (
          system:
          f {
            inherit system;
            pkgs = import inputs.nixpkgs { inherit system; };
          }
        );

      # Every top-level directory with a flake.nix is a template
      templateDirs = builtins.attrNames (
        lib.filterAttrs (
          name: type: type == "directory" && builtins.pathExists (./. + "/${name}/flake.nix")
        ) (builtins.readDir ./.)
      );

      # Template flakes have no lock files, so evaluate their outputs with inputs pinned by this
      # flake's lock file instead of resolving them
      loadTemplate =
        dir:
        let
          flake = import (./. + "/${dir}/flake.nix");
          templateInputs = builtins.mapAttrs (name: _: inputs."templates-${name}") (flake.inputs or { });
          self = flake.outputs (templateInputs // { inherit self; }) // {
            outPath = ./. + "/${dir}";
          };
        in
        self;
    in
    {
      devShells = forEachSupportedSystem (
        { pkgs, system }:
        {
          default = pkgs.mkShellNoCC {
            packages = [
              (pkgs.writeShellApplication {
                name = "format";
                text = ''
                  git ls-files '*.nix' | xargs nix fmt
                '';
              })
              inputs.self.formatter.${system}
            ];
          };
        }
      );

      checks = forEachSupportedSystem (
        { pkgs, system }:
        {
          formatting =
            pkgs.runCommand "check-formatting"
              {
                nativeBuildInputs = [ inputs.self.formatter.${system} ];
                src = lib.fileset.toSource {
                  root = ./.;
                  fileset = lib.fileset.fileFilter (file: file.hasExt "nix") ./.;
                };
              }
              ''
                cp -r --no-preserve=mode "$src" src
                treefmt --ci --tree-root src --walk filesystem
                touch "$out"
              '';
        }
        // lib.listToAttrs (
          map (
            dir:
            let
              template = loadTemplate dir;
              shell = template.devShells.${system}.default;

              # Every derivation the template outputs for this system, so that evaluation errors
              # anywhere in the template fail the check
              outputs =
                lib.attrValues template.devShells.${system}
                ++ lib.optional (template ? formatter) template.formatter.${system};
            in
            lib.nameValuePair "template-${dir}" (
              builtins.deepSeq (map (drv: drv.drvPath) outputs) (
                pkgs.runCommand "check-template-${dir}" { } ''
                  export PATH="${lib.makeBinPath (shell.nativeBuildInputs ++ shell.buildInputs)}:$PATH"
                  if ! command -v treefmt > /dev/null; then
                    echo "the ${dir} dev shell doesn't provide treefmt"
                    exit 1
                  fi
                  echo ${shell} > "$out"
                ''
              )
            )
          ) templateDirs
        )
      );

      formatter = forEachSupportedSystem ({ pkgs, ... }: pkgs.nixfmt-tree);

      packages = forEachSupportedSystem (
        { pkgs, system }:
        {
          default = inputs.self.packages.${system}.dvt;

          dvt = pkgs.writeShellApplication {
            name = "dvt";
            bashOptions = [
              "errexit"
              "pipefail"
            ];
            text = ''
              if [ -z "''${1}" ]; then
                echo "no template specified"
                exit 1
              fi

              TEMPLATE=$1

              nix \
                --experimental-features 'nix-command flakes' \
                flake init \
                --template \
                "https://flakehub.com/f/the-nix-way/dev-templates/0.1#''${TEMPLATE}"
            '';
          };
        }
      );
    }

    //

      {
        templates = {
          default = inputs.self.templates.empty;

          bun = {
            path = ./bun;
            description = "Bun development environment";
          };

          c-cpp = {
            path = ./c-cpp;
            description = "C/C++ development environment";
          };

          clojure = {
            path = ./clojure;
            description = "Clojure development environment";
          };

          csharp = {
            path = ./csharp;
            description = "C# development environment";
          };

          cue = {
            path = ./cue;
            description = "Cue development environment";
          };

          deno = {
            path = ./deno;
            description = "Deno development environment";
          };

          dhall = {
            path = ./dhall;
            description = "Dhall development environment";
          };

          elixir = {
            path = ./elixir;
            description = "Elixir development environment";
          };

          elm = {
            path = ./elm;
            description = "Elm development environment";
          };

          empty = {
            path = ./empty;
            description = "Empty dev template that you can customize at will";
          };

          gleam = {
            path = ./gleam;
            description = "Gleam development environment";
          };

          go = {
            path = ./go;
            description = "Go (Golang) development environment";
          };

          hashi = {
            path = ./hashi;
            description = "HashiCorp DevOps tools development environment";
          };

          haskell = {
            path = ./haskell;
            description = "Haskell development environment";
          };

          haxe = {
            path = ./haxe;
            description = "Haxe development environment";
          };

          java = {
            path = ./java;
            description = "Java development environment";
          };

          jupyter = {
            path = ./jupyter;
            description = "Jupyter development environment";
          };

          kotlin = {
            path = ./kotlin;
            description = "Kotlin development environment";
          };

          latex = {
            path = ./latex;
            description = "LaTeX development environment";
          };

          lean4 = {
            path = ./lean4;
            description = "Lean 4 development environment";
          };

          nickel = {
            path = ./nickel;
            description = "Nickel development environment";
          };

          nim = {
            path = ./nim;
            description = "Nim development environment";
          };

          nix = {
            path = ./nix;
            description = "Nix development environment";
          };

          node = {
            path = ./node;
            description = "Node.js development environment";
          };

          ocaml = {
            path = ./ocaml;
            description = "OCaml development environment";
          };

          odin = {
            path = ./odin;
            description = "Odin development environment";
          };

          opa = {
            path = ./opa;
            description = "Open Policy Agent development environment";
          };

          php = {
            path = ./php;
            description = "PHP development environment";
          };

          platformio = {
            path = ./platformio;
            description = "PlatformIO development environment";
          };

          presenterm = {
            path = ./presenterm;
            description = "Presenterm development environment";
          };

          powershell = {
            path = ./powershell;
            description = "PowerShell development environment";
          };

          protobuf = {
            path = ./protobuf;
            description = "Protobuf development environment";
          };

          pulumi = {
            path = ./pulumi;
            description = "Pulumi development environment";
          };

          purescript = {
            path = ./purescript;
            description = "Purescript development environment";
          };

          python = {
            path = ./python;
            description = "Python development environment";
          };

          r = {
            path = ./r;
            description = "R development environment";
          };

          ruby = {
            path = ./ruby;
            description = "Ruby development environment";
          };

          rust = {
            path = ./rust;
            description = "Rust development environment";
          };

          scala = {
            path = ./scala;
            description = "Scala development environment";
          };

          shell = {
            path = ./shell;
            description = "Shell script development environment";
          };

          swi-prolog = {
            path = ./swi-prolog;
            description = "Swi-prolog development environment";
          };

          swift = {
            path = ./swift;
            description = "Swift development environment";
          };

          typst = {
            path = ./typst;
            description = "Typst development environment";
          };

          vlang = {
            path = ./vlang;
            description = "Vlang developent environment";
          };

          zig = {
            path = ./zig;
            description = "Zig development environment";
          };

          # Aliases
          c = inputs.self.templates.c-cpp;
          cpp = inputs.self.templates.c-cpp;
        };
      };
}
