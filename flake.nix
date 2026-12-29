{
  description = "Codex Harness reports and subscription vocabulary.";
  inputs.base.url = "github:LiGoldragon/build-base";
  inputs.logos.url = "github:LiGoldragon/logos-zero/750804a0b434367d558c5fd5ab0a198effc6ccd2";
  outputs = { self, base, logos }: base.lib.workspaceOutputs {
    cargoNix = ./Cargo.nix;
    extraChecks = { pkgs, toolchain, ... }: {
      fmt = pkgs.runCommand "signal-codex-harness-nexus-fmt" { nativeBuildInputs = [ toolchain ]; } ''
        rustfmt --edition 2024 --check ${./src}/lib.rs ${./src}/following.rs ${./src}/hook.rs
        touch "$out"
      '';
      generated = pkgs.runCommand "signal-codex-harness-nexus-generated" {
        nativeBuildInputs = [ logos.packages.${pkgs.stdenv.hostPlatform.system}.logos-zero ];
      } ''
        mkdir -p "$PWD/configuration/nexus"
        echo '{ 4096 4096 4096 }' > "$PWD/configuration/nexus/logos-zero.datom"
        export XDG_CONFIG_HOME="$PWD/configuration"
        logos-zero "Generate.{ [ ${./logos}/signal.logos ] $PWD/generated }"
        diff -u ${./src/generated/signal.rs} generated/signal.rs
        touch "$out"
      '';
    };
    memberChecks = { check, ... }: {
      signal-codex-harness-nexus = check "signal-codex-harness-nexus" [ "datom" ];
    };
  };
}
