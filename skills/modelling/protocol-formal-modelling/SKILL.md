---
name: protocol-formal-modelling
description: Build, audit, and verify formal protocol specifications combining Dolev-Yao AAA models (Verifpal), multi-party state/risk/escrow transition systems (Lean 4 + Veil), reverse-engineered external SDK/venue models, split defect catalogs, and unified offline Nix flake checks. Use when asked to formally model, specify, or prove security and state-sync invariants of a protocol or multi-venue system.
---

# 📚 Protocol Formal Modelling (`protocol/`)

Extract, specify, and machine-verify coupled cryptographic and state-transition protocols from source code, specifications, and external venue SDKs using Nix-provisioned provers (`verifpal`, Lean 4 + `veil`, `cvc5`, `z3`).

## Requires & Strict Harness

- **Effort (`🏋️`):** High+. Abort if low-effort or small model is forced on orchestration.
- **Nix-Only Tooling:** All provers (`verifpal`, `lean` 4.35.0 built with `-DLEAN_PLATFORM_TARGET`, `$VEIL_SRC`, `z3`, `lld`, `unzip`) must come from a declarative Nix shell (`nix develop` or target `protocol/flake.nix`). Never run runtime package managers (`npm`, `pip`, `elan`, `cargo install`).
- **Workspace Isolation:** Never mutate an active developer working tree. Create an isolated `git worktree` or clone under `/tmp/<repo>-<target>/` before rebasing, editing, or running provers.
- **Fail-Closed Pipeline:** Do not silently skip prover passes, weaken invariants (`assume` in place of `invariant`), trust unverified SMT goals (`veil.smt.trust true`), or leave `sorry`. On any infrastructure, prover, or ambiguity blocker, stop dependent work and ask the human.
- **File-Mediated Subagent Orchestration:** Split orthogonal verification passes across worker subagents (`veil-state-modelling`, `verifpal-aaa-modelling`, external SDK reverse-engineering) communicating strictly via durable Markdown files (`subagents/<pass>.md`).

---

## 1. Mathematical System Model

Model an $N$-party asynchronous protocol (e.g., Coordinator $P$, Enclave $E$, Venues $V_1, \dots, V_m$, Client $C$, Solver $S$) as:

1. **Product State & Partial Transition Morphisms:**
   $$\Sigma = \Sigma_P \times \Sigma_E \times \prod_{k=1}^{m} \Sigma_{V_k} \times \Sigma_{\text{net}}, \qquad T_a : \Sigma \times I_a \rightharpoonup \Sigma \times O_a.$$
   Factor non-commuting multi-step actions explicitly as $T_a = T_{a,r} \circ \dots \circ T_{a,1}$ (e.g., admission fence $\to$ durable journal cursor $\to$ co-signature $\to$ sequencer inclusion $\to$ block finality). Commuting two steps in implementation when $T_{a,j} \circ T_{a,i} \neq T_{a,i} \circ T_{a,j}$ is a primary source of race/stranding bugs.

2. **Asynchronous Observation Functors & Synchronization Pullbacks:**
   Each external venue $V_k$ exposes delayed, lossy, or split-frame projections $\pi_{k,c} : \Sigma_{V_k} \to \mathcal{O}_{k,c}$ indexed by channel posets $(W_{k,c}, \le)$ (`update_id`, per-slot `nonce`, `trade_id`, block `executed_at`).
   - Define the **consistent view pullback**
     $$V_k^{\text{ready}} = \{(o_1, \dots, o_r) \in \prod_c \mathcal{O}_{k,c} \mid \mu_1(o_1) = \dots = \mu_r(o_r) \land \neg\text{hold}(o)\}$$
     outside which risk-increasing actions are gated or conservatively bounded.
   - Track **commitment handoff**: every admitted in-flight action $c \in \mathcal{C}$ contributes worst-case risk/debit $\Delta R(c)$ until the venue view watermark strictly dominates $c$'s completion witness ($w_{\text{venue}} \ge w_{\text{commit}}(c)$), preventing both double-counting and premature release.

3. **Asymmetric Multi-Signature Pullbacks:**
   When a venue requires multiple signatures or tokens $(s_1, s_2)$ over projections $\pi_1 : \text{Tx} \to M_1$ and $\pi_2 : \text{Tx} \to M_2$ (e.g., L2 Poseidon2 hash vs L1 EIP-191 text), compute $\ker(\pi_1)$ and $\ker(\pi_2)$ explicitly:
   - Identify fields omitted by each projection ($\text{Memo} \notin \pi_{\text{L2}}$, $\text{ExpiredAt} \notin \pi_{\text{L1}}$, $\text{chainId} \notin \pi_{\text{auth}}$, $Q \notin H_{\text{Schnorr}}(R \parallel m)$).
   - Verify whether the fiber product $\text{Tx} \to M_1 \times_{\text{Nonce} \times \text{Acct}} M_2$ is injective on security-critical fields across all honest co-signers.

4. **Convex / Piecewise Risk & Solvency Laws:**
   Express admission, maintenance, and escrow settlement over integer/fixed-point lattices ($\mathbb{Z}$) with explicit directional rounding ($\lfloor \cdot \rfloor$ for credits/equity, $\lceil \cdot \rceil$ for requirements/fees):
   - **Initial / Open Admission:** $\forall \sigma \xrightarrow{\text{admit}} \sigma',\; R_{\text{init}}(\sigma') \le E_{\text{conservative}}(\sigma')$.
   - **Conservation & Zero-Stranding:** Across every escrow/rebalance DAG state $s \in \{\text{Open}, \text{Claimed}, \text{Funded}, \text{Payout}, \text{Refund}, \text{Paid}, \text{Refunded}, \text{Expired}\}$, total claimed + refunded + in-transit value never exceeds funded collateral, and no reachable terminal state strands user funds.

---

## 2. Reverse-Engineering External Venues & Epistemic Split

Never treat an external venue or L2 sequencer as an idealized atomic dictionary.

1. **Infer External Venue Semantics from Ground Truth:**
   Inspect pinned SDK sources (e.g., Go/Rust/TS transaction builders, hashers, Schnorr/Poseidon circuits), protobuf/JSON wire codecs, rate-limit/error tables, and client sync workarounds to extract:
   - Account/sub-account index hierarchy and key-slot overwrite/nonce rules;
   - Exact byte/field preimages of every signature and auth token;
   - Sequencer acceptance vs in-block revert vs closed-block finality (`status`, error strings, `executed_at == 0` windows);
   - WebSocket frame splitting, silent channels (e.g., omitted incoming transfers), and history pagination cursor semantics (`<` vs `<=`).
   Document the inferred venue model in its own standalone file (`protocol/finding/<venue>-venue-model.md`) and formalize it in both Verifpal and Lean Veil.

2. **Strict Defect Ownership Partition:**
   - **Owned Subsystem Defects (`BUG-01..BUG-NN`):** Flaws in the audited codebase's state machine, co-signer validation, sync watermarks, client signing, or recovery logic $\to$ `protocol/finding/05-defects-and-counterexamples.md` + executable counterexample witnesses in `BugCounterexamples.lean` / `*-deployment.vp`.
   - **Standalone Upstream Venue Issues (`<VENUE>-01..<VENUE>-MM`):** Pure upstream venue/engine limitations outside the audited subsystem's code $\to$ strictly isolated in `protocol/finding/<venue>-venue-issues.md`.

---

## 3. Canonical `protocol/` Directory Layout

Organize deliverables under `<subproject>/protocol/` with **only `flake.nix` and `flake.lock` at the root**:

```text
protocol/
├── flake.nix          # Unified Nix flake: checks.{verifpal,veil}, packages, devShells.default
├── flake.lock         # Locked nixpkgs + pinned Lake/Veil git & static solver inputs
├── aaa/               # Symbolic Dolev-Yao cryptographic & AAA models (*.vp)
├── state/             # Lean 4 + Veil project (lean-toolchain, lakefile.lean, lake-manifest.json, *.lean)
└── finding/           # All Markdown specs, venue models, split bug catalogs, and prover matrix (*.md)
    ├── outline.md
    ├── README.md
    ├── <venue>-venue-model.md
    ├── 01-state-sync.md .. 04-<domain>.md
    ├── 05-defects-and-counterexamples.md
    ├── 06-prover-verification-and-progress.md
    └── <other-venue>-venue-issues.md
```

---

## 4. Parallel Execution & Verification Pipeline

1. **Context & Boundary Pass:** Map entry points, journal/persistence schemas, lock scopes, co-signer allowlists, and venue SDK wire types into `/tmp/.../context.md`.
2. **Parallel Subagent Passes (`🏋️: high`, 15+ min prover budgets):**
   - *AAA / Crypto Worker* (`verifpal-aaa-modelling`): Audit and author `protocol/aaa/*.vp`; run multi-session exhaustion (`--sessions 2, 4, 6, 8, 16` + `--auto-queries`) with `trunc = 0`.
   - *State & Sync Workers* (`veil-state-modelling`): Partition coupled state machines across modular `.lean` files (`<Venue>VenueModel`, `SyncAndCommitments`, `RiskAndAdmission`, `RebalanceAndWithdrawal`, `LiquidationProtocol`, `BugCounterexamples`). Prove invariants inductively (`veil.smt.trust false`), cross-check with `z3`, prove nonlinear integer bounds with `omega`, and run `#model_check interpreted` + `#simulate interpreted`.
3. **Consolidation & Sandbox Gate:**
   - Verify every candidate bug against exact `file:line` source and reproduce a minimal trace in Veil or Verifpal (`fp-check`).
   - Apply `clear-technical-writing` / ASD-STE100-guided prose across `protocol/finding/*.md` and verify zero broken relative links across the repo.
   - Run `nix flake check -L` inside `protocol/` so both `checks.verifpal` and `checks.veil` pass inside the networkless Nix sandbox before committing and pushing.
