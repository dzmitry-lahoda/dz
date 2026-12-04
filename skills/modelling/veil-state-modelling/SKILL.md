---
name: veil-state-modelling
description: Author, prove, model-check, simulate, and Nix-package multi-party state protocol models and bug counterexamples in Lean 4 + Veil. Covers kernel-reconstructed SMT proofs (veil.smt.trust false), z3 cross-checking, omega integer valuation theorems, finite-sort total orders for simultaneous unbounded proof and BFS model checking, executable counterexample modules, and offline Nix flake builds.
---

# 📚 Lean 4 + Veil State Protocol Modelling

Build machine-checked transition systems, quantitative invariants, and shortest counterexample witnesses in **Lean 4 + Veil** (`leanprover/lean4:v4.35.0`, `verse-lab/veil`). When translating an existing `.tla` + `.cfg` specification, load `tla-to-veil` alongside this skill.

## 1. Environment & Native FFI Rules

- Use the Nix-provisioned Veil shell (`VEIL_SRC`, `lean` built with `-DLEAN_PLATFORM_TARGET`, `llvmPackages.libcxxStdenv`, `-fuse-ld=lld`, `z3`, `unzip`).
- **Always verify via `lake build <RootTarget>`** (not bare `lean <file>.lean`): `lake build` automatically supplies `--load-dynlib` for `libQq_Qq.so`, `libauto_Auto.so`, `libcvc5_cvc5.so`, and `libsmt_Smt.so` and serializes package locks cleanly.
- If a parent repository `.gitignore` ignores `*.json`, add `!lake-manifest.json` in `state/.gitignore` so `lake-manifest.json` stays tracked.
- For pure offline Nix `checks.veil` derivations (`nix flake check`), follow [references/nix-offline-flake.md](references/nix-offline-flake.md).

---

## 2. Simultaneous Unbounded Proofs & Finite `#model_check`

Veil's `#model_check interpreted` and `#simulate interpreted` require `FinEncodableInjOnly` on state sorts; raw unbounded `Nat`/`Int` state fields block finite enumeration, while small `BitVec`s obscure unbounded monotonicity proofs.

**Pattern — Uninterpreted Domain Sorts + `TotalOrder` Instantiation:**

```lean
veil module SyncProtocol

type watermark
relation le_w : watermark -> watermark -> Prop
instantiate tot_w : TotalOrder watermark le_w

individual accepted_floor : watermark
individual view_wm : watermark

after_init {
  accepted_floor := *;
  view_wm := accepted_floor
}

action ingestUpdate (w : watermark) = {
  require le_w accepted_floor w;
  accepted_floor := w;
  view_wm := w
}

safety [monotonic_floor] le_w accepted_floor view_wm

set_option veil.smt.trust false in
#check_invariants

-- Simultaneous finite explicit-state BFS & trace fuzzing:
#model_check interpreted [watermark = 3]
#simulate interpreted [watermark = 4] 5000 30

end SyncProtocol
```

- Uninterpreted sorts (`watermark`, `nonce`, `tx_time`, `intent_id`) let `cvc5`/`z3` prove inductive invariants over **arbitrary unbounded cardinalities** while `#model_check interpreted [sort = k]` exhaustively explores the finite quotient!

---

## 3. Factoring Quantitative Math (`omega`) from Control Topology (`veil module`)

Nonlinear or multi-variable fixed-point inequalities (bps price bands, maintenance/initial margin boxes, fee caps, coalesced transfer tolerances `a / 2`) can cause SMT timeouts if embedded directly inside large multi-relation Veil transition systems.

**Two-Layer Architecture:**

1. **Layer 0 — Pure Lean Arithmetic Namespace (`omega`, zero `sorry`):**
   Prove exact integer (`Int` / `Nat`) valuation, conservation, disjointness, and rounding theorems in a standalone `namespace <Domain>Math ... end <Domain>Math` in the same `.lean` file:
   - Example: prove `within_band_400bps_implies_venue_500bps`, `flat_deficit_disjoint_from_breach_and_healthy`, or `escrow_settle_conserves_solvency` universally over `Int` using `by omega`.
2. **Layer 1 — Veil Transition Module (`veil module`):**
   Lift the proved algebraic predicates as clean relations/ghost invariants or bounded integer state transitions, and discharge inductive transition preservation with:
   ```lean
   set_option veil.smt.trust false
   set_option veil.smt.solver "cvc5" -- kernel proof reconstruction!
   #check_invariants
   ```
   Cross-check critical modules with `z3` (`#check_invariants (solver := "z3")`) and symbolic bounded traces (`sat trace { ... } by bmc`, `unsat trace { ... } by bmc`).

---

## 4. Executable Bug Counterexample Modules

Never leave a discovered state-machine bug as prose-only. Encode the exact unpatched control flow in `BugCounterexamples.lean` (or a dedicated contrast module) and let Veil synthesize and verify the shortest witness trace during `lake build`:

```lean
veil module BuggyCursorInversion

-- Encode exact unpatched action ordering from source file:line
...
safety [no_stranded_escrow] !(funded ∧ cursor_after_funding ∧ terminal_expired)

-- Emit minimal BFS witness + fuzz trace without failing `lake build`:
set_option veil.violationIsError false in
#model_check interpreted

set_option veil.violationIsError false in
#simulate interpreted 200 15

end BuggyCursorInversion
```

Pair every counterexample module with:
1. Exact `file:line` anchor in the audited codebase;
2. The broken safety invariant;
3. The patched transition ordering proved safe (`veil.smt.trust false`, `0` violations) in the main specification module.

---

## 5. Verification Quality Gate

Before reporting completion on any Veil suite, verify and record per `.lean` file:
- `lake build` exit status `0`, **`0 sorry`**, and **`0` trusted SMT goals** (`veil.smt.trust false`) across all normative protocol modules;
- Count of kernel-reconstructed `cvc5` VCs, `z3` cross-check VCs, and pure Lean `omega` theorems;
- Symbolic BMC `unsat` / `sat` queries, `#model_check interpreted` explored distinct states, `#simulate interpreted` trace/step counts, and synthesized bug witness traces.
