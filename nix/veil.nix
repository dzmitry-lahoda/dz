{ pkgs, veilSrc }:
shellArgs:

(pkgs.mkShell.override { stdenv = pkgs.llvmPackages.libcxxStdenv; }) (
  shellArgs // {
    VEIL_SRC = veilSrc;
    LAKE_NO_CACHE = "true";
    LAKE_ARTIFACT_CACHE = "false";
    packages = shellArgs.packages ++ (with pkgs; [
      curl
      llvmPackages.lld
      unzip
      z3
    ]);
  }
  // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    # Veil's cvc5 plugin uses libc++, while the Lean package uses libstdc++.
    buildInputs = [ pkgs.llvmPackages.libcxx pkgs.stdenv.cc.cc.lib ];
    # LLD resolves references to symbols in earlier cvc5 dependency archives.
    NIX_CFLAGS_LINK = "-fuse-ld=lld";
    NIX_LDFLAGS = "-lc++ -rpath ${pkgs.lib.makeLibraryPath [ pkgs.llvmPackages.libcxx ]}";
  }
)
