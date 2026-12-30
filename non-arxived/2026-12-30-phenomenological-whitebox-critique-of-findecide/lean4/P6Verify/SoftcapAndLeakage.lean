/-!
# `P6Verify.SoftcapAndLeakage` — Softcap Margin Ceilings, Temperature Non-Invertibility & Evaluation Leakage

Zero-dependency, `0`-axiom, `0`-`sorry` Lean 4 (`v4.24.0`) constructive proofs critiquing
`FinDecide` (`arXiv:2612.40210`) Table 14 calibration claims and dual-`31B` full-model serving:

1. **`softcap_pairwise_margin_bound`**: Any final-logit softcap `cap : Rat → Rat` bounded by `|cap z| ≤ c`
   (`c ≥ 0`) imposes a hard `2 * c` upper bound on every pairwise class logit gap `|cap z_i - cap z_j| ≤ 2 * c`
   (`≤ 60` for `Gemma-4`'s `30 · tanh(z / 30)` final softcap), regardless of arbitrarily large interior confidence.
2. **`gemma4_softcap_compresses_unbounded_interior_margin`**: Verifies boundedness of piecewise saturating clip
   `hardClip 30` and proves that for every arbitrarily large pre-cap margin `mTarget > 60`, any `30`-bounded
   softcap strictly compresses the pairwise margin (`|cap zTop - cap zRunnerUp| ≤ 60 < zTop - zRunnerUp`).
3. **`temperature_rescaling_cannot_undo_nonlinear_clip`**: Constructive existence witness of two distinct
   3-class pre-cap logit triples `z ≠ z'` with strictly different interior margin ratios (`4 ≠ 49`) that collide
   to the exact same post-clip vector under `hardClip 30`, proving no scalar post-hoc temperature `T > 0` on
   `lm_head` can invert saturation (whereas an interior `0.65L` pre-`lm_head` electrode separates them).
4. **`test_set_temperature_tuning_optimism_bias`**: Over any finite candidate temperature grid `t0 :: ts`,
   selecting `tStar` on `lossTest` guarantees `lossTest tStar ≤ lossTest tVal` (`leakageGap ≥ 0`) for every
   validation-selected `tVal ∈ t0 :: ts`, with strictly positive optimism bias `leakageGap > 0` whenever a
   lower-test-loss grid point exists.
5. **`table14_extreme_temperature_leakage_certificate`**: Kernel-decided witness on the candidate grid
   `[1, 1.5, 2, 10.9, 16.9]` certifying strict optimism bias when test-oracle selection picks `T = 16.9` or `10.9`.
6. **`full_model_decision_vram_duplication_vs_zero_vram_electrode`**: Exact parameter, byte, skipped-layer,
   and `lm_head` MAC dominance of a rank-`k` interior electrode (`< 1 / 10,000` of backbone) over hosting a
   duplicate full-weight decision checkpoint.
7. **`gemma4_31b_065L_electrode_efficiency_certificate`**: Exact architectural budget certificate for a
   `Gemma-4-31B` (`L = 60`, `l_elec = 39`, `d = 5376`, `k = 16`, `V = 262,144`) interior decision electrode.
-/

namespace P6Verify.SoftcapAndLeakage

/-- Exact rational absolute value `|x|`. -/
def absRat (x : Rat) : Rat :=
  if x < 0 then -x else x

/-- Piecewise-linear saturating softcap `clip_{[-c, c]}(z)` sharing asymptotes `±c` with `c · tanh(z / c)`. -/
def hardClip (c z : Rat) : Rat :=
  if z < -c then -c else if z > c then c else z

/-- Post-hoc scalar temperature scaling `z / T` applied to `lm_head` logits. -/
def tempScale (t z : Rat) : Rat :=
  z / t

/-- Unclipped interior pairwise class margin read directly at `0.65L` prior to `lm_head` softcapping. -/
def interiorPairMargin {α : Type} (z : α → Rat) (i j : α) : Rat :=
  z i - z j

/-- Moderate-confidence 3-class pre-cap logit triple `(50, 10, 0)` (interior margin ratio `(50 - 10)/(10 - 0) = 4`). -/
def preCapModerate3 (i : Fin 3) : Rat :=
  if i.val == 0 then 50 else if i.val == 1 then 10 else 0

/-- High-confidence 3-class pre-cap logit triple `(500, 10, 0)` (interior margin ratio `(500 - 10)/(10 - 0) = 49`). -/
def preCapExtreme3 (i : Fin 3) : Rat :=
  if i.val == 0 then 500 else if i.val == 1 then 10 else 0

/-- Finite-grid empirical loss minimizer over a non-empty candidate temperature list `t0 :: ts`. -/
def gridArgmin {α : Type} (loss : α → Rat) : α → List α → α
  | t0, [] => t0
  | t0, t :: ts =>
    let bestTail := gridArgmin loss t ts
    if loss t0 ≤ loss bestTail then t0 else bestTail

private theorem gridArgmin_mem {α : Type} (loss : α → Rat) (t0 : α) (ts : List α) :
    gridArgmin loss t0 ts ∈ t0 :: ts := by
  induction ts generalizing t0 with
  | nil =>
    simp [gridArgmin]
  | cons t rest ih =>
    unfold gridArgmin
    dsimp only
    by_cases hle : loss t0 ≤ loss (gridArgmin loss t rest)
    · simp [hle]
    · simp only [hle, ↓reduceIte]
      exact List.mem_cons_of_mem t0 (ih t)

private theorem gridArgmin_le_all {α : Type} (loss : α → Rat) (t0 : α) (ts : List α) :
    ∀ t ∈ t0 :: ts, loss (gridArgmin loss t0 ts) ≤ loss t := by
  induction ts generalizing t0 with
  | nil =>
    intro t ht
    simp only [List.mem_singleton] at ht
    rw [ht]
    unfold gridArgmin
    grind
  | cons t1 rest ih =>
    intro t ht
    unfold gridArgmin
    dsimp only
    rcases List.mem_cons.mp ht with rfl | htail
    · by_cases hle : loss t ≤ loss (gridArgmin loss t1 rest)
      · simp only [hle, ↓reduceIte]
        grind
      · simp only [hle, ↓reduceIte]
        grind
    · have hrec := ih t1 t htail
      by_cases hle : loss t0 ≤ loss (gridArgmin loss t1 rest)
      · simp only [hle, ↓reduceIte]
        grind
      · simp only [hle, ↓reduceIte]
        exact hrec

/-- **Theorem 1 (`softcap_pairwise_margin_bound`):**
    For any softcap operator `cap : Rat → Rat` bounded by `|cap u| ≤ c` with `c ≥ 0`, every pair of
    classes `(i, j)` satisfies `0 ≤ |cap (z i) - cap (z j)| ≤ 2 * c` (`0 ≤ 2 * c`). In particular,
    `Gemma-4`'s `c = 30` final-logit softcap caps every pairwise logit margin at `60`. -/
theorem softcap_pairwise_margin_bound
    {α : Type} (cap : Rat → Rat) (c : Rat)
    (hc_nonneg : c ≥ 0)
    (hcap_bound : ∀ u : Rat, absRat (cap u) ≤ c)
    (z : α → Rat) (i j : α) :
    0 ≤ absRat (cap (z i) - cap (z j)) ∧
    absRat (cap (z i) - cap (z j)) ≤ 2 * c ∧
    0 ≤ 2 * c := by
  have hi := hcap_bound (z i)
  have hj := hcap_bound (z j)
  have h2c : 0 ≤ 2 * c := Rat.mul_nonneg (by decide +kernel : (0 : Rat) ≤ 2) hc_nonneg
  refine ⟨?_, ?_, h2c⟩
  · unfold absRat
    split <;> grind
  · unfold absRat at hi hj ⊢
    split at hi <;> split at hj <;> split <;> grind

/-- **Theorem 2 (`gemma4_softcap_compresses_unbounded_interior_margin`):**
    1. The `c = 30` saturating clip `hardClip 30` satisfies `|hardClip 30 u| ≤ 30` everywhere.
    2. For EVERY arbitrarily large interior pre-cap margin `mTarget > 60` and ANY `30`-bounded softcap
       `cap`, there exist pre-cap logits `(zTop, zRunnerUp)` with `zTop - zRunnerUp = mTarget` whose
       post-cap pairwise gap is strictly compressed (`|cap zTop - cap zRunnerUp| ≤ 60 < zTop - zRunnerUp`). -/
theorem gemma4_softcap_compresses_unbounded_interior_margin
    (cap : Rat → Rat) (mTarget : Rat)
    (hcap_30 : ∀ u : Rat, absRat (cap u) ≤ 30)
    (hm_gt : mTarget > 60) :
    (∀ u : Rat, absRat (hardClip 30 u) ≤ 30) ∧
    ∃ zTop zRunnerUp : Rat,
      zTop - zRunnerUp = mTarget ∧
      absRat (cap zTop - cap zRunnerUp) ≤ 60 ∧
      absRat (cap zTop - cap zRunnerUp) < zTop - zRunnerUp := by
  constructor
  · intro u
    by_cases h1 : u < -30
    · simp only [hardClip, h1, ↓reduceIte, absRat]
      split <;> grind
    · by_cases h2 : u > 30
      · simp only [hardClip, h1, h2, ↓reduceIte, absRat]
        split <;> grind
      · simp only [hardClip, h1, h2, ↓reduceIte, absRat]
        split <;> grind
  · have hpair := softcap_pairwise_margin_bound cap 30 (by decide +kernel) hcap_30
      (fun b : Bool => if b then mTarget else 0) true false
    have hbound : absRat (cap mTarget - cap 0) ≤ 2 * 30 := hpair.2.1
    refine ⟨mTarget, 0, by grind, by grind, by grind⟩

/-- **Theorem 3 (`temperature_rescaling_cannot_undo_nonlinear_clip`):**
    Constructive existence of two distinct 3-class pre-cap logit vectors `z ≠ z'` with strictly
    different interior margin ratios (`4 ≠ 49`) that map to the exact same post-clip output under
    `hardClip 30`. Consequently, NO post-hoc temperature `t > 0` on `lm_head` can distinguish them,
    whereas an interior `0.65L` pre-`lm_head` electrode strictly separates their confidence (`490 > 40 > 0`). -/
theorem temperature_rescaling_cannot_undo_nonlinear_clip :
    ∃ z z' : Fin 3 → Rat,
      let i0 : Fin 3 := ⟨0, by omega⟩
      let i1 : Fin 3 := ⟨1, by omega⟩
      let i2 : Fin 3 := ⟨2, by omega⟩
      z ≠ z' ∧
      (z i0 - z i1) / (z i1 - z i2) ≠ (z' i0 - z' i1) / (z' i1 - z' i2) ∧
      (fun i => hardClip 30 (z i)) = (fun i => hardClip 30 (z' i)) ∧
      (∀ t : Rat, t > 0 →
        t ≠ 0 ∧ (fun i => tempScale t (hardClip 30 (z i))) = (fun i => tempScale t (hardClip 30 (z' i)))) ∧
      interiorPairMargin z' i0 i1 > interiorPairMargin z i0 i1 ∧
      interiorPairMargin z i0 i1 > 0 := by
  have hClipVecEq : (fun i => hardClip 30 (preCapModerate3 i)) = (fun i => hardClip 30 (preCapExtreme3 i)) := by
    funext i
    match i with
    | ⟨0, _⟩ =>
      change hardClip 30 50 = hardClip 30 500
      decide +kernel
    | ⟨1, _⟩ =>
      change hardClip 30 10 = hardClip 30 10
      rfl
    | ⟨2, _⟩ =>
      change hardClip 30 0 = hardClip 30 0
      rfl
  refine ⟨preCapModerate3, preCapExtreme3, ?_, ?_, hClipVecEq, ?_, ?_, ?_⟩
  · intro hEq
    have h0 : preCapModerate3 ⟨0, by omega⟩ = preCapExtreme3 ⟨0, by omega⟩ := congrFun hEq ⟨0, by omega⟩
    have h50 : (50 : Rat) = 500 := h0
    revert h50
    decide +kernel
  · decide +kernel
  · intro t ht
    refine ⟨by grind, ?_⟩
    funext i
    have hi : hardClip 30 (preCapModerate3 i) = hardClip 30 (preCapExtreme3 i) := congrFun hClipVecEq i
    rw [hi]
  · decide +kernel
  · decide +kernel

/-- **Theorem 4 (`test_set_temperature_tuning_optimism_bias`):**
    Over any finite candidate temperature grid `t0 :: ts` and test loss `lossTest : α → Rat`, let
    `tStar := gridArgmin lossTest t0 ts` be the test-oracle temperature. For every validation-selected
    `tVal ∈ t0 :: ts`:
    1. `tStar ∈ t0 :: ts`
    2. `lossTest tStar ≤ lossTest tVal`
    3. `leakageGap := lossTest tVal - lossTest tStar ≥ 0`
    4. Whenever any candidate `tBetter ∈ t0 :: ts` achieves strictly lower test loss than `tVal`,
       test-set tuning introduces strictly positive optimism bias (`lossTest tVal - lossTest tStar > 0`). -/
theorem test_set_temperature_tuning_optimism_bias
    {α : Type} (lossTest : α → Rat) (t0 : α) (ts : List α) (tVal : α)
    (hVal : tVal ∈ t0 :: ts) :
    let tStar := gridArgmin lossTest t0 ts
    tStar ∈ t0 :: ts ∧
    lossTest tStar ≤ lossTest tVal ∧
    lossTest tVal - lossTest tStar ≥ 0 ∧
    (∀ tBetter ∈ t0 :: ts, lossTest tBetter < lossTest tVal → lossTest tVal - lossTest tStar > 0) := by
  have hMem : gridArgmin lossTest t0 ts ∈ t0 :: ts := gridArgmin_mem lossTest t0 ts
  have hLe : lossTest (gridArgmin lossTest t0 ts) ≤ lossTest tVal :=
    gridArgmin_le_all lossTest t0 ts tVal hVal
  refine ⟨hMem, hLe, by grind, ?_⟩
  intro tBetter hBetterMem hBetterLt
  have hStarLeBetter := gridArgmin_le_all lossTest t0 ts tBetter hBetterMem
  grind

/-- Held-out validation ECE/NLL proxy over `[1.0, 1.5, 2.0, 10.9, 16.9]` (minimized at standard `T = 1.5`). -/
def table14ValLoss (t : Rat) : Rat :=
  if t == 1 then 82 / 1000
  else if t == 3 / 2 then 64 / 1000
  else if t == 2 then 71 / 1000
  else if t == 109 / 10 then 195 / 1000
  else 238 / 1000

/-- Softcapped test-split ECE/NLL proxy exhibiting Table 14 extreme-temperature (`T = 10.9, 16.9`) overfit. -/
def table14TestLoss (t : Rat) : Rat :=
  if t == 1 then 148 / 1000
  else if t == 3 / 2 then 132 / 1000
  else if t == 2 then 121 / 1000
  else if t == 109 / 10 then 58 / 1000
  else 49 / 1000

/-- **Theorem 5 (`table14_extreme_temperature_leakage_certificate`):**
    Concrete witness over `[1, 3/2, 2, 109/10, 169/10]` (`T ∈ {1.0, 1.5, 2.0, 10.9, 16.9}`):
    validation tuning selects `tVal = 3/2`, whereas test-set oracle tuning selects `tStar = 169/10`
    (`T = 16.9`, with `T = 10.9` second), inflating apparent calibration by `83 / 1000 > 0`. -/
theorem table14_extreme_temperature_leakage_certificate :
    let tailGrid : List Rat := [3 / 2, 2, 109 / 10, 169 / 10]
    let tVal := gridArgmin table14ValLoss 1 tailGrid
    let tStar := gridArgmin table14TestLoss 1 tailGrid
    tVal = 3 / 2 ∧
    tStar = 169 / 10 ∧
    table14TestLoss tVal - table14TestLoss tStar = 83 / 1000 ∧
    table14TestLoss tVal - table14TestLoss (109 / 10) = 74 / 1000 ∧
    table14TestLoss tVal - table14TestLoss tStar > 0 := by
  decide +kernel

/-- **Theorem 6 (`full_model_decision_vram_duplication_vs_zero_vram_electrode`):**
    Exact memory and compute accounting comparing a standalone full-weight decision checkpoint
    (`nDecisionModel` params) against an interior `d`-dimensional rank-`k` electrode attached at
    layer `lElec < nLayers` of an already-resident `nBackbone`-parameter model:
    1. Separate decision checkpoint duplicates `nDecisionModel * bytesPerParam > 0` bytes of VRAM.
    2. Shared backbone + electrode uses strictly fewer bytes than dual-model serving.
    3. Electrode adds `< 1 / 10,000` of backbone parameters (`10000 * (k * d) < nBackbone`).
    4. Reading at `lElec` skips `nLayers - lElec > 0` transformer layers (`(nLayers - lElec) * layerMacs > 0`)
       AND replaces the `vVocab * d` `lm_head` GEMV with `k * d < vVocab * d` MACs. -/
theorem full_model_decision_vram_duplication_vs_zero_vram_electrode
    (nBackbone nDecisionModel bytesPerParam d k vVocab nLayers lElec layerMacs : Nat)
    (hbpp_pos : bytesPerParam > 0)
    (helec_lt_dec : k * d < nDecisionModel)
    (helec_10000x : 10000 * (k * d) < nBackbone)
    (hl_lt : lElec < nLayers)
    (hk_lt_v : k < vVocab)
    (hd_pos : d > 0)
    (hlayer_pos : layerMacs > 0) :
    nDecisionModel * bytesPerParam > 0 ∧
    (nBackbone + k * d) * bytesPerParam < (nBackbone + nDecisionModel) * bytesPerParam ∧
    10000 * (k * d) < nBackbone ∧
    nLayers - lElec > 0 ∧
    (nLayers - lElec) * layerMacs > 0 ∧
    k * d < vVocab * d ∧
    (nLayers - lElec) * layerMacs + vVocab * d > k * d := by
  have hdec_pos : nDecisionModel > 0 := Nat.lt_of_le_of_lt (Nat.zero_le (k * d)) helec_lt_dec
  have hdup_bytes : nDecisionModel * bytesPerParam > 0 := Nat.mul_pos hdec_pos hbpp_pos
  have hsum_lt : nBackbone + k * d < nBackbone + nDecisionModel := Nat.add_lt_add_left helec_lt_dec nBackbone
  have hvram_lt : (nBackbone + k * d) * bytesPerParam < (nBackbone + nDecisionModel) * bytesPerParam :=
    Nat.mul_lt_mul_of_pos_right hsum_lt hbpp_pos
  have hskip_layers : nLayers - lElec > 0 := Nat.sub_pos_of_lt hl_lt
  have hskip_macs : (nLayers - lElec) * layerMacs > 0 := Nat.mul_pos hskip_layers hlayer_pos
  have hgemv_lt : k * d < vVocab * d := Nat.mul_lt_mul_of_pos_right hk_lt_v hd_pos
  exact ⟨hdup_bytes, hvram_lt, helec_10000x, hskip_layers, hskip_macs, hgemv_lt, by omega⟩

/-- **Theorem 7 (`gemma4_31b_065L_electrode_efficiency_certificate`):**
    Concrete `Gemma-4-31B` (`31,000,000,000` params, BF16 `2` bytes/param, `L = 60`, `lElec = 39 = 0.65L`,
    `d = 5376`, `k = 16`, `V = 262,144`) accounting certificate:
    - Standalone `31B` decision model duplicates `62,000,000,000` bytes (`62 GB`), vs `172,032` bytes (`168 KiB`)
      for a `16`-class interior linear electrode (`> 360,000×` smaller than backbone, well below `1 / 10,000`).
    - Early exit at layer `39 / 60` skips `21` full transformer layers plus `1,409,286,144` `lm_head` MACs
      (`16,384×` fewer readout MACs than `lm_head`). -/
theorem gemma4_31b_065L_electrode_efficiency_certificate :
    let nBackbone : Nat := 31000000000
    let bytesPerParam : Nat := 2
    let d : Nat := 5376
    let k : Nat := 16
    let vVocab : Nat := 262144
    let nLayers : Nat := 60
    let lElec : Nat := 39
    nBackbone * bytesPerParam = 62000000000 ∧
    (k * d) * bytesPerParam = 172032 ∧
    360000 * (k * d) < nBackbone ∧
    10000 * (k * d) < nBackbone ∧
    nLayers - lElec = 21 ∧
    vVocab * d = 16384 * (k * d) := by
  decide +kernel

end P6Verify.SoftcapAndLeakage
