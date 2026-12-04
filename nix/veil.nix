{ pkgs, lean, veilSrc }:

(pkgs.mkShell.override { stdenv = pkgs.llvmPackages.libcxxStdenv; }) (
  {
    VEIL_SRC = veilSrc;
    LAKE_NO_CACHE = "true";
    LAKE_ARTIFACT_CACHE = "false";
    packages = with pkgs; [
      lean
      curl
      git
      llvmPackages.lld
      nodejs_22
      unzip
      z3
    ];
  }
  // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
    # Veil's cvc5 plugin uses libc++, while the Lean package uses libstdc++.
    buildInputs = [ pkgs.llvmPackages.libcxx pkgs.stdenv.cc.cc.lib ];
    NIX_LDFLAGS = "-lc++";
  }
)
