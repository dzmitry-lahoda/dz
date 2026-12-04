---
name: model-improvement
description: Review and simplify formal protocol, lifecycle, and state-machine models while preserving semantics and verification coverage. Use to reduce entities, mutable fields, actions, or repeated checks, or to reconcile state and symbolic signing models with implementation and findings.
---

# Improve formal models

## Establish what the model must explain

- Pin the baseline revision and locate the repository's verification entry point. Record the named properties, expected successes and counterexamples, finite domains, depth or session bounds, and proof trust settings that apply to the edit.
- Map domain actors, state owners, and boundaries. For each lifecycle transition under review, identify the guard, the evidence it reads, when that evidence was observed, and what it updates. Check interactions where another feature can change the result. Include restart, retries, stale observations, and partial success when relevant.
- Cross-check implementation, findings, and adjacent models. Follow caller-supplied values, signed terms, accepting principals, and external observations until their meanings are clear. Cite source locations and mark scenario assumptions. Distinguish corrections to modeled behavior from reductions that preserve it. Use the corrected model as the equivalence baseline when both are needed.

## Reduce along real boundaries

- **Derive a field** when its value follows from other state at every modeled observation point. Check initial states and every writer, including reset and replay. Record fixed premises as constants or comments. Keep independent histories and observations when a property compares them with current state.
- **Use an enum** for mutually exclusive or ordered states. Enumerate the reachable combinations of the old flags and map each to a case. Preserve combinations that can occur during failure or recovery.
- **Index repeated entities** by their real identity. Factor common transitions while preserving per-entity ownership, guards, records, and asymmetric branches. Count declarations separately from stored values.
- **Decompose orthogonally** by ownership and effects. For each candidate component, list its reads, writes, and observed events. Keep independently changing facts in separate fields. Express each cross-component dependency as an explicit input, event, or invariant. A staged view and its last published snapshot can diverge. Current authorization and the evidence attached to a pending attempt can have different lifetimes.
- **Share a proof or check** when one obligation entails the others under the same assumptions. A longer bounded reachability check can cover shorter bounds if an always-enabled step preserves the relevant state, observations, and final predicate. Check action counts, fairness, and liveness separately when they matter.
- In symbolic signing models, retain principals, keys, messages, and signed fields when they express independent trust or compromise boundaries. A state model may derive two credentials from one atomic issuance while the signing model still verifies each credential separately.

## Check the reduction

1. Write a mapping from old states and action labels to the new representation. For an exact reduction, check initial states and, for each reachable mapped state and grounded action, compare enabledness, successor sets and property observations. Include rejected actions and self-loops when relevant. Compare traces, or establish the appropriate simulation relation, if steps are split, combined, or hidden. State the direction and the properties it preserves. Equal state counts alone leave transitions and observations unchecked.
2. Use induction for reconstructible fields where practical. Use exhaustive comparison to a fixpoint for small finite domains. State the domain and bound for any bounded result. If an independent verifier or subagent is available and authorized, give it the baseline, patch and preservation claims to check. A small negative control in a temporary model can establish that a comparison detects a lost guard or a dropped observation.
3. Run the repository's full verification entry point on the final source. Check that each intended witness appears and each excluded trace stays excluded. Keep the existing proof trust settings and search limits unless the change calls for a documented adjustment. Treat truncated searches and failed proof reconstruction as unresolved checks. A solver verdict and kernel acceptance provide different evidence. A factored helper may change how the modeling language treats an action guard, so verify the generated semantics.
4. Update findings with source evidence, model references and deliberate behavior changes. Report before and after counts for entities, field declarations, actions or lines where informative. State which properties were proved, which finite models were compared, and which assumptions remain open. Use the requested findings location or the repository's established location.
