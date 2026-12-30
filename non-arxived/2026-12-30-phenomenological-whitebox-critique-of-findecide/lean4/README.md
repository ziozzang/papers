# `P6Verify` — Zero-Dependency Lean 4 (`v4.24.0`) Verification Package

Machine-checked formal verification suite for the white-box architectural critique of `FinDecide` (`arXiv:2612.40210`, *"FinDecide: Evaluating Decision Models for Korean Financial AI Services"*).

## Quick Verification (`< 5 s`, Zero Network or Mathlib Dependencies)

```bash
lake build
lake env lean P6VerifyCheck.lean
```

`P6VerifyCheck` inspects the compiled Lean 4 kernel environment at build time and enforces:
1. `0` project-declared `axiom`s (`0` hidden assumptions).
2. `0` `sorryAx` (`0` incomplete proofs).
3. Axiom dependencies restricted strictly to Lean 4's standard foundation `[propext, Quot.sound, Classical.choice]`.
4. `>= 18` substantive hand-written public theorems across all four `P6Verify` submodules (`23` verified).

## Module & Theorem Structure (`23` Substantive Constructive Theorems)

1. **`P6Verify/SoftcapAndLeakage.lean`** (*Table 14 Softcap Calibration Illusion, Test-Set Temperature Leakage & `0.65L` Electrode Efficiency* — `7` theorems):
   - `softcap_pairwise_margin_bound`
   - `gemma4_softcap_compresses_unbounded_interior_margin`
   - `temperature_rescaling_cannot_undo_nonlinear_clip`
   - `test_set_temperature_tuning_optimism_bias`
   - `table14_extreme_temperature_leakage_certificate`
   - `full_model_decision_vram_duplication_vs_zero_vram_electrode`
   - `gemma4_31b_065L_electrode_efficiency_certificate`

2. **`P6Verify/BenignTrapAndAnagram.lean`** (*Tables 10–11 Guardrail FPR-vs-FNR Coupling, Korean Word-Anagram Blindness & MGS Nullspace Annihilation* — `5` theorems):
   - `bow_guardrail_perm_invariance_zero_margin`
   - `positional_electrode_separates_perm_pair`
   - `raw_probe_benign_trap_false_positive`
   - `mgs_nullspace_benign_trap_annihilation`
   - `rank2_mgs_dual_financial_trap_deprojection`

3. **`P6Verify/SpanDilutionAndDualDacc.lean`** (*Table 2 `BankMathBench` `97% Det -> 52-72% Loc` Span Dilution vs. Single-Prefill Dual-Span `dACC`* — `5` theorems):
   - `pooled_terminal_readout_span_dilution`
   - `bankmathbench_8x_reasoning_to_answer_dilution_certificate`
   - `single_scalar_terminal_probe_cannot_localize_4way`
   - `dual_span_dacc_zero_cross_dilution`
   - `four_way_localization_accuracy_factorization`

4. **`P6Verify/CrossLingualEngramAndModality.lean`** (*`FENCE` EN->KO Script-Offset MGS Parity, `KFinEval` `0`-VJP Statutory Engram vs. Full-SFT VLM Drift & `DualEvasion-Audio` `< 78.6%` Collapse* — `6` theorems):
   - `script_offset_induces_cross_lingual_drop_and_mgs_recovery`
   - `unlabeled_mean_offset_recovers_exact_script_direction`
   - `full_sft_vlm_drift_vs_zero_vjp_engram_invariance`
   - `statutory_engram_exact_prefix_routing_no_false_trigger`
   - `terminal_lexical_dominance_collapses_audio_prosody`
   - `dualevasion_audio_786_majority_baseline_collapse_certificate`
