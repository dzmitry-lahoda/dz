{
  description = "Review agents development shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    trailmark = {
      url = "github:trailofbits/trailmark/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    necessist = {
      url = "github:trailofbits/necessist/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dylint.url = "github:trailofbits/dylint/pull/2216/head";
    verifpal = {
      url = "github:symbolicsoft/verifpal";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };
    agent-skills = {
      url = "github:Kyure-A/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agentic-awesome-skills = {
      url = "github:sickn33/agentic-awesome-skills/50444cb5d63c32d339e5dd719b19b06dc86d12e0";
      flake = false;
    };
    asd-ste100-skill = {
      url = "github:danyuchn/asd-ste100-skill/c5026c9e262e62bf8c500a46a195a92b2469765f";
      flake = false;
    };
    awesome-copilot = {
      url = "github:github/awesome-copilot/661f6a79af554bc8dde726805b757a35b3a6224a";
      flake = false;
    };
    caveman = {
      url = "github:JuliusBrussee/caveman/b4ee71d557d96e3cbc14f88fa6e953a1362865f5";
      flake = false;
    };
    cloudflare-security-audit = {
      url = "github:cloudflare/security-audit-skill/b76cf16b6b6b9d386f37ca15dbc8b4d292c9a7f6";
      flake = false;
    };
    dba-review = {
      url = "github:dhdtech/dba-review/a43f0a60da6283ef8c8838d32e36d7a50b9ace59";
      flake = false;
    };
    eli5 = {
      url = "github:DreambigOu/ELI5/a766623b062331fdde53467001379b4ddf3acc2f";
      flake = false;
    };
    i-have-adhd = {
      url = "github:ayghri/i-have-adhd/658a9d0ff51e087300d864d8fa3569426337f997";
      flake = false;
    };
    luckys-agent-skills = {
      url = "github:luckys/agent-skills/8a36591aa9cc75cb5eabe73178b846a343c1fedf";
      flake = false;
    };
    luckys-rest-api = {
      url = "github:luckys/agent-skills/93eae4e16779e5d1d3c65e1a715d0afd678cafbe";
      flake = false;
    };
    tomzx-agents = {
      url = "github:tomzx/agents/c2dd6af25f2205a73e087ecd8b447a0bae850f84";
      flake = false;
    };
    tla-to-veil = {
      url = "github:verse-lab/veil/v4.36.0";
      flake = false;
    };
    trailofbits-skills = {
      url = "github:trailofbits/skills/149d7b21f4067765b82e67029730b42d228ef4b4";
      flake = false;
    };
    trailofbits-skills-curated = {
      url = "github:trailofbits/skills-curated/6d05be4889017b06fb15069f371afd220daffb62";
      flake = false;
    };
    wshobson-agents = {
      url = "github:wshobson/agents/36715e2bc3094d584612ec4cf91d290bfb526ac8";
      flake = false;
    };
    mewt = {
      url = "github:trailofbits/mewt/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      nixpkgs,
      nixpkgs-unstable,
      trailmark,
      necessist,
      mewt,
      ...
    }:
    let
      supportedSystems = [ "x86_64-linux" ];

      agentLib = inputs.agent-skills.lib.agent-skills;
      skillConfig = import ./nix/skills.nix { inherit inputs; };
      selection = agentLib.selectSkills {
        inherit (skillConfig) sources skills;
        catalog = { };
      };
      skillBundle =
        system:
        agentLib.mkBundle {
          pkgs = nixpkgs.legacyPackages.${system};
          inherit selection;
        };

      mkSkillInstaller =
        { pkgs, target }:
        let
          bundle = skillBundle pkgs.system;
        in
        if target == "codex" then
          agentLib.mkSyncProgram {
            mode = "local";
            programName = "skills-install-codex";
            inherit pkgs bundle;
            targets = {
              codex = agentLib.defaultLocalTargets.codex // {
                enable = true;
              };
            };
          }
        else if target == "agy" then
          agentLib.mkSyncProgram {
            mode = "local";
            programName = "skills-install-agy";
            inherit pkgs bundle;
            targets.antigravity = agentLib.defaultLocalTargets.antigravity // {
              enable = true;
              structure = "symlink-tree";
            };
          }
        else
          throw "Unknown target: ${target}";

      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      packages = forAllSystems (system: {
        agent-skills-bundle = skillBundle system;
        agy =
          (import nixpkgs-unstable {
            inherit system;
            config.allowUnfreePredicate = pkg: nixpkgs.lib.getName pkg == "antigravity-cli";
          }).antigravity-cli;
      });
      checks = forAllSystems (system: {
        skills = skillBundle system;
      });
      apps = forAllSystems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          skills-install-codex = {
            type = "app";
            program = "${
              mkSkillInstaller {
                inherit pkgs;
                target = "codex";
              }
            }/bin/skills-install-codex";
          };
          skills-install-agy = {
            type = "app";
            program = "${
              mkSkillInstaller {
                inherit pkgs;
                target = "agy";
              }
            }/bin/skills-install-agy";
          };
        }
      );
      devShells = forAllSystems (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfreePredicate =
              pkg:
              builtins.elem (nixpkgs.lib.getName pkg) [
                "codeql"
                "coderabbit-cli"
                "devin-cli"
              ];
          };
          unstablePkgs = import nixpkgs-unstable { inherit system; };
          commonPackages = [
            pkgs.bashInteractive
            pkgs.codeql
            (pkgs.callPackage ./nix/coderabbit-cli.nix { })
            pkgs.devin-cli
            pkgs.postgresql
            trailmark.packages.${system}.default
            necessist.packages.${system}.default
            inputs.verifpal.packages.${system}.default
            pkgs.semgrep
            pkgs.uv
            pkgs.sqruff
            pkgs.secretspec
            pkgs.jdk17_headless
            pkgs.nodejs_22
            unstablePkgs.elan
            unstablePkgs.cvc5
            pkgs.tlaplus
            pkgs.quint
            unstablePkgs.squawk
            pkgs.git
            pkgs.difftastic
            pkgs.ripgrep
            pkgs.jujutsu
            pkgs.eza
            # Mewt's upstream overlay passes the removed zlib.static argument.
            ((mewt.inputs.crane.mkLib pkgs).buildPackage {
              src = mewt.outPath;
              nativeBuildInputs = [ pkgs.pkg-config ];
              buildInputs = [ pkgs.sqlite ];
              doCheck = false; # Match upstream's native package.
            })
            unstablePkgs.bun
            unstablePkgs.apm-cli
            unstablePkgs.slack-cli
            unstablePkgs.ast-grep
            unstablePkgs.google-cloud-sdk
            inputs.dylint.packages.${system}.default
            unstablePkgs.rust-analyzer
            unstablePkgs.curl
            unstablePkgs.llvmPackages.clang
            unstablePkgs.llvmPackages.libcxx
            unstablePkgs.llvmPackages.lld
            unstablePkgs.unzip
            unstablePkgs.zipperposition
            unstablePkgs.z3
            unstablePkgs.cadical
            unstablePkgs.gmp
            unstablePkgs.libpoly
          ];
          mkAgentShell =
            target:
            unstablePkgs.mkShell {
              shellHook = "${
                mkSkillInstaller {
                  inherit pkgs;
                  inherit target;
                }
              }/bin/skills-install-${target}";
              packages = commonPackages;
            };
        in
        rec {
          default = agy;
          codex = mkAgentShell "codex";
          agy = mkAgentShell "agy";
        }
      );
    };
}
