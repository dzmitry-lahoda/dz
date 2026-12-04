# Sandboxed Offline Nix Flake Recipe for Lean 4 + Veil

Pure Nix derivations (`nix flake check`) disable network access and strip `.git` directories from `flake = false` inputs. Upstream Veil Lake graphs trigger four offline traps unless handled in the derivation's temporary workdir (keeping repo `lakefile.lean` and `lake-manifest.json` untouched):

1. **Lake `"type": "git"` Manifest Resolution:** Without `.git`, Lake attempts `git fetch`/`checkout` and fails.
   - **Fix:** Copy all 12 Lake package inputs (`veil`, `proofwidgets`, `aesop`, `batteries`, `lentil`, `Lasso`, `VerifiedHAMT`, `Loom`, `smt`, `Qq`, `cvc5`, `auto`) into `$TMPDIR/work/.lake/packages/<name>`, rewrite `require veil from git ...` in `lakefile.lean` to `require veil from ".lake/packages/veil"`, and rewrite `lake-manifest.json` via `jq`:
     ```sh
     jq '.packages |= map({type: "path", scope, name, manifestFile, inherited, dir: (".lake/packages/" + .name), configFile})' \
       lake-manifest.json > lake-manifest.json.tmp && mv lake-manifest.json.tmp lake-manifest.json
     ```
2. **`lean-cvc5` Network Zip Download (`cvc5Enums`):** `cvc5/lakefile.lean` downloads `cvc5-Linux-<arch>-static.zip` (`1.3.2`) via `curl`.
   - **Fix:** Pre-fetch the static archive with `pkgs.fetchurl`, `unzip -q` into `.lake/packages/cvc5`, run `lean --run .lake/packages/cvc5/PreBuild.lean ".lake/packages/cvc5/cvc5-${cvc5Target}/include/cvc5" .lake/packages/cvc5/cvc5`, and stub `target cvc5Enums _pkg : Unit := do return pure ()` via `awk`.
3. **`ProofWidgets4` `npm` Build Step:** `proofwidgets` commits prebuilt `widget/js/*.js` in git, yet declares `needs := #[widgetJsAll]`.
   - **Fix:** `sed -i 's/needs := #\[widgetJsAll\]//' .lake/packages/proofwidgets/lakefile.lean`.
4. **`lean-auto` `zipperposition` Check:** `auto` checks `.lake/packages/auto/.lake/build/zipperposition.exe` and curls GitHub releases if absent.
   - **Fix:** Write a 2-line executable stub `#!/bin/sh\nexit 1` at that path.
5. **Toolchain & Linker Alignment:**
   - Override `lean4` with `cmakeFlags = previous.cmakeFlags ++ [ "-DLEAN_PLATFORM_TARGET=${stdenv.hostPlatform.config}" ];` so `lean-cvc5` locates its native `.so`.
   - Use `llvmPackages.libcxxStdenv` with `NIX_CFLAGS_LINK = "-fuse-ld=lld"`, `NIX_LDFLAGS = "-lc++ -rpath ${lib.makeLibraryPath [ pkgs.llvmPackages.libcxx ]}"`, `LAKE_NO_CACHE = "true"`, and `LAKE_ARTIFACT_CACHE = "false"`.
   - Split into two derivations: `veilDeps` (`lake build Veil`, installing `.lake/packages` to `$out/packages`) and `veilCheck` (copying `${veilDeps}/packages` + `state/*.lean` and running `lake build <Target>`).
