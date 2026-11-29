  outputs =
    {
      self,
      nixpkgs,
      zig2nix,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};

      zigPatched = zig2nix.packages.${system}.zig-src-master.overrideAttrs (old: {
        postPatch = (old.postPatch or "") + ''
          substituteInPlace lib/std/zig/system.zig \
            --replace-fail 'if (std.SemanticVersion.parse(release)) |ver| {' \
                           'const rel_num = mem.sliceTo(release, 45); const trim_end = if (mem.count(u8, rel_num, ".") > 2) mem.lastIndexOfScalar(u8, rel_num, 46).? else rel_num.len; if (std.SemanticVersion.parse(rel_num[0..trim_end])) |ver| {'
        '';
      });

      # 1. Defined here in `let ... in` (Fixed-Output Derivation with network access)
      zigDeps = pkgs.stdenvNoCC.mkDerivation {
        name = "dotfiles-zig-deps";
        src = pkgs.lib.fileset.toSource {
          root = ./.;
          fileset = pkgs.lib.fileset.unions [
            ./build.zig
            ./build.zig.zon
          ];
        };
        nativeBuildInputs = [
          zigPatched
          pkgs.cacert
        ];
        buildPhase = ''
          export ZIG_GLOBAL_CACHE_DIR="$TMPDIR/zig-cache"
          export ZIG_LOCAL_CACHE_DIR="$TMPDIR/zig-local"
          zig build --fetch
          mkdir -p "$out"
          cp -r "$ZIG_GLOBAL_CACHE_DIR/p" "$out/p"
        '';
        dontInstall = true;
        outputHashMode = "recursive";
        outputHashAlgo = "sha256";
        outputHash = pkgs.lib.fakeHash;
      };
    in
    {
      devShells.${system}.default = pkgs.mkShellNoCC {
        name = "dotfiles ci";
        packages = [ zigPatched ];
      };

      # 2. Referenced here in the offline build/test derivation
      packages.${system}.zig-build-test-all =
        pkgs.runCommandLocal "zig-build-test-all"
          {
            src = ./.;
            nativeBuildInputs = [ zigPatched ];
          }
          ''
            export ZIG_LOCAL_CACHE_DIR="$TMPDIR/.zig-cache"
            export ZIG_GLOBAL_CACHE_DIR="$TMPDIR/.cache/zig"
            mkdir -p "$ZIG_LOCAL_CACHE_DIR" "$ZIG_GLOBAL_CACHE_DIR"
            ln -s "${zigDeps}/p" "$ZIG_GLOBAL_CACHE_DIR/p"
            cd "$src"
            zig build test --summary all
            touch "$out"
          '';
    };
