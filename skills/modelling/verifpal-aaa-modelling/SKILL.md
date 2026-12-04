---
name: verifpal-aaa-modelling
description: Model and verify cryptographic AAA, 2-of-2/quorum co-signing, key rotation, enclave attestation, auth tokens, and cross-deployment domain separation in Verifpal (attacker [active]). Covers projection-kernel analysis, avoiding term-depth search truncation (trunc = 0), guarded vs encrypted wire confidentiality, bug-vs-fix contrast models, and multi-session exhaustion matrices.
---

# 📚 Verifpal Symbolic AAA & Cryptographic Modelling

Verify authentication, authorization, accountability (AAA), key-share isolation, enclave attestation, and domain-separation protocols under an active Dolev-Yao network adversary (`attacker [active]`) using Nix-provisioned `verifpal`.

## 1. Cryptographic Extraction Checklist

Before writing `.vp` models, extract exact byte-level domain bindings from source code and venue SDKs:

1. **Preimage Projection Table:** For every signature, MAC, Schnorr challenge, or bearer token $s_i = \text{Sign}_{k_i}(\pi_i(m))$, list every protocol field (`chain_id`, `app_id`, `environment`, `account_id`, `key_slot`, `epoch`, `nonce`, `expiry`, `amount`, `recipient`/`memo`, `request_id`) and mark whether $\pi_i$ binds or omits it.
2. **Composite Quorum / Dual-Sig Binding:** When 2-of-2 shares or coupled `(L1Sig, L2Sig)` pairs sign distinct projections $\pi_1(m) \neq \pi_2(m)$, model both projections faithfully with `HASH(...)` over **only** the fields actually present in each preimage so Verifpal can test splice, downgrade, and cross-chain replay attacks.
3. **Client / Co-Signer Oracle Surfaces:** Check whether any client, Turnkey policy, solver, or enclave signs a server-supplied digest/message (`bindingMessage`, `ownerMessage`, `funding.recipient`) before verifying the full structural payload locally. Model unverified signing as a dedicated oracle `.vp` file.

---

## 2. Structural Idioms & Avoiding Truncation (`trunc = 0` Gate)

Every normative `.vp` run **must** finish with **zero `[search truncated: ...]` warnings** (`trunc = 0`).

1. **Eliminate Self-Round-Trip `CONCAT`/`SPLIT` Depth Blowups:**
   - **Anti-pattern:** `Service -> Journal: [CONCAT(a, b, c)]` followed by `Journal -> Service: [blob]` and `a, b, c = SPLIT(blob)` inside a multi-session graph causes recursive term substitution and `[search truncated: term depth]`.
   - **Fix:** Split pre-crash `Service` and post-crash `RestartedService` principals across `Journal` and transmit discrete guarded components `[a], [b], [c]` (or `HASH`-bound state commitments) instead of nested `CONCAT`/`SPLIT` wrappers.
2. **Guarded Wire `[x]` vs Confidentiality (`confidentiality?`):**
   - In Verifpal, `[x]` on a message (`A -> B: [x]`) authenticates integrity/origin (preventing active tampering) **without** hiding `x` from the passive/active observer!
   - If a channel represents server-authenticated TLS carrying a secret share or read token, encrypt explicitly (`PKE_ENC(pkServer, secret)` or session `ENC(k_tls, secret)`) — never rely on `[secret]` for `confidentiality?`.
3. **Bug-vs-Fix Contrast Models:**
   - For cross-deployment replay (`environment` / `chain_id` / `app_id` omissions) or unverified signing oracles, place both the vulnerable construction (expected `FAIL` / `a1`) and the domain-separated fix (expected `PASS` / `a0`) in a focused `*-deployment.vp` or `*-oracle.vp` model so `verifpal verify --result-code` regression-tests both behaviors simultaneously (e.g. `a1a0`).
4. **Stateless Replay Accounting:**
   - When a real protocol lacks a server-issued challenge (relying instead on journal `request_id` deduplication or a 120 s engine byte-dedup window), document why plain `authentication?` without `[fresh_challenge]` yields `a1` (replay within window) vs freshness-bound `authentication?` yielding `a0`.

---

## 3. Multi-Session Exhaustion Protocol

Never stop at default `--sessions 2` alone. Run a progressive depth sweep and record a verification matrix (`finding/06-prover-verification-and-progress.md`):

```sh
for s in 2 4 6 8 16; do
  for f in protocol/aaa/*.vp; do
    out=$(verifpal verify --sessions "$s" "$f" 2>&1)
    code=$(verifpal verify --quiet --result-code --sessions "$s" "$f")
    trunc=$(printf "%s\n" "$out" | grep -c "search truncated" || true)
    printf "s=%-2d %-30s code=%-26s trunc=%d\n" "$s" "$(basename "$f")" "$code" "$trunc"
  done
done
```

Also run `verifpal verify --auto-queries` on each model to sweep generated confidentiality/authentication permutations. Require:
1. `trunc == 0` across all reported session depths (at minimum `--sessions 6` for heavy multi-party/rotation models and `--sessions 8..16` for core signing/deployment models);
2. Invariant `--result-code` strings across every session depth $s \ge 2$;
3. Explicit documentation of every intentional `a1` (`FAIL`) query in the suite.
