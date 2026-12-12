{
  description = "Review agents development shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    trailmark = {
      # url = "github:trailofbits/trailmark/main";
      url = "github:trailofbits/trailmark/pull/75/head";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    necessist = {
      url = "github:trailofbits/necessist/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dylint.url = "github:trailofbits/dylint/pull/2216/head";
    verifpal.url = "github:symbolicsoft/verifpal/master";
    semgrep.url = "git+https://github.com/semgrep/semgrep?ref=develop&shallow=1&submodules=1";
    agent-skills = {
      url = "github:Kyure-A/agent-skills-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agentic-awesome-skills = {
      url = "github:sickn33/agentic-awesome-skills/78acbe3f333315cfdd887c81a11aa1ffe42f8e64";
      flake = false;
    };
    asd-ste100-skill = {
      url = "github:danyuchn/asd-ste100-skill/6f7bb361ae9b97a9fcb5f5c57cbac40eacf2d438";
      flake = false;
    };
    awesome-copilot = {
      url = "github:github/awesome-copilot/f95f1b4c3b153984e3da2744cef395c2355d0a44";
      flake = false;
    };
    caveman = {
      url = "github:JuliusBrussee/caveman/b4ee71d557d96e3cbc14f88fa6e953a1362865f5";
      flake = false;
    };
    cloudflare-security-audit = {
      url = "github:cloudflare/security-audit-skill/c1c8a8c1471069fb0e188eeaff69b8e8db6564a8";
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
      url = "github:ayghri/i-have-adhd/58494af57962b2d7a996b4d419474380a299af5e";
      flake = false;
    };
    luckys-agent-skills = {
      url = "github:luckys/agent-skills/8a36591aa9cc75cb5eabe73178b846a343c1fedf";
      flake = false;
    };
    tomzx-agents = {
      url = "github:tomzx/agents/c2dd6af25f2205a73e087ecd8b447a0bae850f84";
      flake = false;
    };
    tla-to-veil = {
      url = "github:verse-lab/veil/v4.35.0";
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
      url = "github:wshobson/agents/a30778f8c4e6b0a87567941b7cca4f534bf642b6";
      flake = false;
    };
    mewt.url = "github:trailofbits/mewt/main";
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
          let
            agyInstallers = nixpkgs.lib.mapAttrsToList (
              name: _:
              agentLib.mkSyncProgram {
                mode = "local";
                programName = "skills-install-agy-${name}";
                inherit pkgs;
                bundle = "${bundle}/${name}";
                targets.antigravity = {
                  enable = true;
                  dest = ".agents/skills/${name}";
                  structure = "link";
                };
              }
            ) selection;
          in
          pkgs.writeShellApplication {
            name = "skills-install-agy";
            text = nixpkgs.lib.concatMapStringsSep "\n" (
              installer: "${installer}/bin/${installer.name}"
            ) agyInstallers;
          }
        else
          throw "Unknown target: ${target}";

      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in
    {
      packages = forAllSystems (system: {
        agent-skills-bundle = skillBundle system;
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
            config.allowUnfreePredicate = pkg: nixpkgs.lib.getName pkg == "codeql";
          };
          unstablePkgs = import nixpkgs-unstable { inherit system; };
          commonPackages = [
            pkgs.bashInteractive
            pkgs.codeql
            pkgs.postgresql
            trailmark.packages.${system}.default
            necessist.packages.${system}.default
            inputs.verifpal.packages.${system}.default
            inputs.semgrep.packages.${system}.default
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
            mewt.packages.${system}.default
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
