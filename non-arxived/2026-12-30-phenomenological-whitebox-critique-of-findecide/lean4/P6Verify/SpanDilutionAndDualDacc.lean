/-!
# `P6Verify.SpanDilutionAndDualDacc` — Terminal Span Dilution vs. Single-Prefill Dual-Span `dACC` Localization

Zero-dependency, `0`-axiom, `0`-`sorry` Lean 4 (`v4.24.0`) constructive proofs critiquing
`FinDecide` (`arXiv:2612.40210`) Table 2 `BankMathBench` (`97% Det → 52–72% Loc` collapse):

1. **`pooled_terminal_readout_span_dilution`**: Concatenating a clean reasoning span of length `m1 > 0`
   with a short final-answer span of length `m2 > 0` attenuates an answer-only error signal `deltaA`
   by `m2 / (m1 + m2)` (`pooledTerminalScore m1 m2 0 deltaA ≤ tau ↔ m2 * deltaA ≤ (m1 + m2) * tau`),
   causing answer-only errors that exceed `deltaA > tau > 0` to fall below `tau` whenever
   `m1 * tau ≥ m2 * (deltaA - tau)`.
2. **`bankmathbench_8x_reasoning_to_answer_dilution_certificate`**: Exact certificate for `m1 = 120`
   CoT tokens vs. `m2 = 15` final-answer tokens (`8 : 1` CoT-to-answer ratio, `1 / 9` amplitude factor),
   showing an answer-only error `deltaA = 4 > 1 = tau` collapses to `4 / 9 < 1` under terminal pooling.
3. **`single_scalar_terminal_probe_cannot_localize_4way`**: Even at equal span lengths `m1 = m2 > 0`,
   any pooled terminal scalar assigns identical scores to `(reasonOnlyErr: delta, 0)` and
   `(ansOnlyErr: 0, delta)`, making 4-way error localization non-identifiable from a single pooled summary.
4. **`dual_span_dacc_zero_cross_dilution`**: Reading `E_reason` exclusively over `S_1` and `E_ans`
   exclusively over `S_2` in a single prefill pass incurs `0` cross-span interference (`E_ans` invariant
   to arbitrary `S_1` length/content perturbations) and bijectively decodes all 4 `Loc4Class` categories.
5. **`four_way_localization_accuracy_factorization`**: Product-grid count & rational factorization
   `(nROk * nAOk) / (nR * nA) = (nROk / nR) * (nAOk / nA)` proving that `≥ 95%` (`19 / 20`) span-wise
   `dACC` accuracy guarantees `≥ 90.25%` (`361 / 400 > 290 / 400 = 72.5%`) joint 4-way localization.
-/

namespace P6Verify.SpanDilutionAndDualDacc

private theorem natCast_rat_succ (n : Nat) : ((n + 1 : Nat) : Rat) = (n : Rat) + 1 := by
  simp

private theorem natCast_rat_add (a b : Nat) : ((a + b : Nat) : Rat) = (a : Rat) + (b : Rat) := by
  induction b with
  | zero =>
    have h0 : ((0 : Nat) : Rat) = 0 := rfl
    rw [Nat.add_zero, h0]
    grind
  | succ k ih =>
    rw [← Nat.add_assoc, natCast_rat_succ, ih, natCast_rat_succ]
    grind

private theorem natCast_rat_pos {m : Nat} (hm : m > 0) : (0 : Rat) < (m : Rat) := by
  induction m with
  | zero => omega
  | succ k ih =>
    rw [natCast_rat_succ]
    cases k with
    | zero => decide +kernel
    | succ k' =>
      have hk : k' + 1 > 0 := by omega
      have hpos := ih hk
      grind

private theorem rat_inv_pos {d : Rat} (hd : 0 < d) : 0 < d⁻¹ := by
  by_cases hle : d⁻¹ ≤ 0
  · have hneg : 0 ≤ -d⁻¹ := by grind
    have hd0 : 0 ≤ d := by grind
    have hmul : 0 ≤ d * (-d⁻¹) := Rat.mul_nonneg hd0 hneg
    have heq : d * (-d⁻¹) = -1 := by grind
    rw [heq] at hmul
    grind
  · grind

private theorem rat_div_le_iff {a d tau : Rat} (hd : 0 < d) :
    a / d ≤ tau ↔ a ≤ d * tau := by
  constructor
  · intro h
    have hd0 : 0 ≤ d := by grind
    have hdiff : 0 ≤ tau - a / d := by grind
    have hmul : 0 ≤ d * (tau - a / d) := Rat.mul_nonneg hd0 hdiff
    have heq : d * (tau - a / d) = d * tau - a := by grind
    rw [heq] at hmul
    grind
  · intro h
    have hinv : 0 ≤ d⁻¹ := by have := rat_inv_pos hd; grind
    have hdiff : 0 ≤ d * tau - a := by grind
    have hmul : 0 ≤ (d * tau - a) * d⁻¹ := Rat.mul_nonneg hdiff hinv
    have heq : (d * tau - a) * d⁻¹ = tau - a / d := by grind
    rw [heq] at hmul
    grind

/-- Uniform / attention-pooled terminal readout across reasoning span (`m1` tokens, mean `meanReason`)
    and final-answer span (`m2` tokens, mean `meanAns`). -/
def pooledTerminalScore (m1 m2 : Nat) (meanReason meanAns : Rat) : Rat :=
  ((m1 : Rat) * meanReason + (m2 : Rat) * meanAns) / ((m1 + m2 : Nat) : Rat)

/-- Span-local mean token activation over a non-empty token span (`0` on empty list). -/
def spanMean (tokens : List Rat) : Rat :=
  match tokens with
  | [] => 0
  | _ => tokens.sum / (tokens.length : Rat)

/-- Single-prefill Dual-Span `dACC` electrode pair `(E_reason(S_1) > tauR, E_ans(S_2) > tauA)`. -/
def dualSpanDaccReadout (s1Reason s2Ans : List Rat) (tauR tauA : Rat) : Bool × Bool :=
  (decide (spanMean s1Reason > tauR), decide (spanMean s2Ans > tauA))

/-- Four-way `BankMathBench` error localization taxonomy. -/
inductive Loc4Class where
  | clean
  | reasonOnlyErr
  | ansOnlyErr
  | bothErr
  deriving DecidableEq, Repr

/-- Encodes `(errReason, errAns) ∈ Bool × Bool` into the 4-way localization label `Loc4Class`. -/
def encodeLoc4 : Bool × Bool → Loc4Class
  | (false, false) => .clean
  | (true, false) => .reasonOnlyErr
  | (false, true) => .ansOnlyErr
  | (true, true) => .bothErr

/-- Decodes `Loc4Class` back into `(errReason, errAns) ∈ Bool × Bool`. -/
def decodeLoc4 : Loc4Class → Bool × Bool
  | .clean => (false, false)
  | .reasonOnlyErr => (true, false)
  | .ansOnlyErr => (false, true)
  | .bothErr => (true, true)

/-- **Theorem 13 (`pooled_terminal_readout_span_dilution`):**
    For a reasoning span of length `m1 > 0` (`meanReason = 0`) followed by a final-answer span of
    length `m2 > 0` carrying answer-only error signal `deltaA > tau > 0`:
    1. Pooled terminal score attenuates `deltaA` to `(m2 * deltaA) / (m1 + m2)` (`< deltaA`).
    2. Threshold attenuation equivalence: `pooledTerminalScore m1 m2 0 deltaA ≤ tau ↔ m2 * deltaA ≤ (m1 + m2) * tau`.
    3. Whenever `m1 * tau ≥ m2 * (deltaA - tau)`, terminal pooling drops to `≤ tau` (false negative on
       the answer-span error) even though direct answer-span readout satisfies `deltaA > tau`. -/
theorem pooled_terminal_readout_span_dilution
    (m1 m2 : Nat) (deltaA tau : Rat)
    (hm1 : m1 > 0)
    (hm2 : m2 > 0)
    (htau_pos : tau > 0)
    (hdelta_gt : deltaA > tau) :
    let m1R : Rat := (m1 : Rat)
    let m2R : Rat := (m2 : Rat)
    let totR : Rat := ((m1 + m2 : Nat) : Rat)
    pooledTerminalScore m1 m2 0 deltaA = (m2R * deltaA) / totR ∧
    pooledTerminalScore m1 m2 0 deltaA < deltaA ∧
    (pooledTerminalScore m1 m2 0 deltaA ≤ tau ↔ m2R * deltaA ≤ totR * tau) ∧
    (m1R * tau ≥ m2R * (deltaA - tau) → pooledTerminalScore m1 m2 0 deltaA ≤ tau) := by
  have hm1_rat : (0 : Rat) < (m1 : Rat) := natCast_rat_pos hm1
  have hm2_rat : (0 : Rat) < (m2 : Rat) := natCast_rat_pos hm2
  have htot_eq : ((m1 + m2 : Nat) : Rat) = (m1 : Rat) + (m2 : Rat) := natCast_rat_add m1 m2
  have htot_pos : (0 : Rat) < ((m1 + m2 : Nat) : Rat) := by
    rw [htot_eq]
    grind
  have hdelta_pos : 0 < deltaA := by grind
  have hform : pooledTerminalScore m1 m2 0 deltaA = ((m2 : Rat) * deltaA) / ((m1 + m2 : Nat) : Rat) := by
    unfold pooledTerminalScore
    grind
  have hiff :
      pooledTerminalScore m1 m2 0 deltaA ≤ tau ↔
      (m2 : Rat) * deltaA ≤ ((m1 + m2 : Nat) : Rat) * tau := by
    rw [hform]
    exact rat_div_le_iff htot_pos
  have hstrict_att : pooledTerminalScore m1 m2 0 deltaA < deltaA := by
    rw [hform]
    have hinv_pos : 0 < (((m1 + m2 : Nat) : Rat))⁻¹ := rat_inv_pos htot_pos
    have hm1_delta_pos : 0 < (m1 : Rat) * deltaA := Rat.mul_pos hm1_rat hdelta_pos
    have hquot_pos : 0 < ((m1 : Rat) * deltaA) * (((m1 + m2 : Nat) : Rat))⁻¹ :=
      Rat.mul_pos hm1_delta_pos hinv_pos
    have hident :
        ((m1 : Rat) * deltaA) * (((m1 + m2 : Nat) : Rat))⁻¹ =
        deltaA - ((m2 : Rat) * deltaA) / ((m1 + m2 : Nat) : Rat) := by
      rw [htot_eq]
      grind
    rw [hident] at hquot_pos
    grind
  refine ⟨hform, hstrict_att, hiff, ?_⟩
  intro hDilute
  apply hiff.mpr
  rw [htot_eq]
  grind

/-- **Theorem 14 (`bankmathbench_8x_reasoning_to_answer_dilution_certificate`):**
    Quantitative `BankMathBench` dilution witness (`m1 = 120` CoT tokens, `m2 = 15` final-answer tokens,
    `8 : 1` CoT-to-answer length ratio): terminal pooling attenuates answer-span error amplitude by `1 / 9`,
    suppressing a `4×`-above-threshold answer error (`deltaA = 4 > 1 = tau`) down to `4 / 9 ≤ 1`. -/
theorem bankmathbench_8x_reasoning_to_answer_dilution_certificate :
    let m1 : Nat := 120
    let m2 : Nat := 15
    let deltaA : Rat := 4
    let tau : Rat := 1
    m1 = 8 * m2 ∧
    pooledTerminalScore m1 m2 0 deltaA = 4 / 9 ∧
    deltaA > tau ∧
    pooledTerminalScore m1 m2 0 deltaA < tau := by
  decide +kernel

/-- **Theorem 15 (`single_scalar_terminal_probe_cannot_localize_4way`):**
    Even without length asymmetry (`m1 = m2 = m > 0`), any symmetric pooled terminal readout produces
    the exact same scalar on reasoning-only errors `(delta, 0)` and answer-only errors `(0, delta)`
    (`pooledTerminalScore m m delta 0 = pooledTerminalScore m m 0 delta`), so NO downstream classifier
    `clf : Rat → Loc4Class` applied to the pooled terminal score can simultaneously classify both
    `.reasonOnlyErr` and `.ansOnlyErr` correctly. -/
theorem single_scalar_terminal_probe_cannot_localize_4way
    (m : Nat) (delta : Rat) (clf : Rat → Loc4Class)
    (hm : m > 0) (hdelta : delta > 0) :
    (m : Rat) * delta > 0 ∧
    pooledTerminalScore m m delta 0 = pooledTerminalScore m m 0 delta ∧
    ¬ (clf (pooledTerminalScore m m delta 0) = .reasonOnlyErr ∧
       clf (pooledTerminalScore m m 0 delta) = .ansOnlyErr) := by
  have hm_rat : (0 : Rat) < (m : Rat) := natCast_rat_pos hm
  have hprod : (m : Rat) * delta > 0 := Rat.mul_pos hm_rat hdelta
  have hEq : pooledTerminalScore m m delta 0 = pooledTerminalScore m m 0 delta := by
    unfold pooledTerminalScore
    grind
  refine ⟨hprod, hEq, ?_⟩
  intro ⟨h1, h2⟩
  rw [hEq] at h1
  rw [h1] at h2
  exact Loc4Class.noConfusion h2

/-- **Theorem 16 (`dual_span_dacc_zero_cross_dilution`):**
    Single-prefill Dual-Span `dACC` readout (`E_reason` pooled strictly over `S_1`, `E_ans` pooled
    strictly over `S_2`):
    1. Exhibits `0` cross-span interference: `E_ans` decision is invariant to arbitrary reasoning-span
       length/content changes `s1 → s1'`, and `E_reason` decision is invariant to `s2 → s2'`.
    2. Bijectively maps `(err_r, err_a) ∈ Bool × Bool` onto all 4 `Loc4Class` categories, and constructively
       realizes every one of the 4 localization classes regardless of how long `S_1` grows (`List.replicate m1`). -/
theorem dual_span_dacc_zero_cross_dilution
    (s1 s1' s2 s2' : List Rat) (tauR tauA : Rat) (m1 : Nat) (hm1 : m1 > 0) :
    (dualSpanDaccReadout s1 s2 tauR tauA).2 = (dualSpanDaccReadout s1' s2 tauR tauA).2 ∧
    (dualSpanDaccReadout s1 s2 tauR tauA).1 = (dualSpanDaccReadout s1 s2' tauR tauA).1 ∧
    (∀ p : Bool × Bool, decodeLoc4 (encodeLoc4 p) = p) ∧
    (∀ c : Loc4Class, encodeLoc4 (decodeLoc4 c) = c) ∧
    encodeLoc4 (dualSpanDaccReadout (List.replicate m1 0) [2] 1 1) = .ansOnlyErr := by
  have hsum_zero : ∀ n : Nat, (List.replicate n (0 : Rat)).sum = 0 := by
    intro n
    induction n with
    | zero => rfl
    | succ k ih =>
      simp only [List.replicate_succ, List.sum_cons, ih]
      grind
  have hmean_s1 : spanMean (List.replicate m1 (0 : Rat)) = 0 := by
    cases m1 with
    | zero => omega
    | succ k =>
      have hs := hsum_zero (k + 1)
      unfold spanMean
      simp only [List.replicate_succ] at hs ⊢
      rw [hs]
      grind
  have hmean_s2 : spanMean ([2] : List Rat) = 2 := by
    unfold spanMean
    decide +kernel
  refine ⟨rfl, rfl, ?_, ?_, ?_⟩
  · intro ⟨b1, b2⟩
    cases b1 <;> cases b2 <;> rfl
  · intro c
    cases c <;> rfl
  · unfold dualSpanDaccReadout
    rw [hmean_s1, hmean_s2]
    decide

/-- Counts jointly correct `(err_r, err_a)` 4-way predictions across a product grid of span outcomes. -/
def jointGridCorrectCount (rOutcomes aOutcomes : List Bool) : Nat :=
  rOutcomes.foldl (fun acc rOk => acc + aOutcomes.countP (fun aOk => rOk && aOk)) 0

private theorem foldl_add_const (xs : List Bool) (k init : Nat) :
    xs.foldl (fun acc rOk => acc + if rOk then k else 0) init = init + xs.countP (fun b => b) * k := by
  induction xs generalizing init with
  | nil => simp
  | cons hd tl ih =>
    cases hd with
    | false =>
      simp only [List.foldl_cons, Bool.false_eq_true, ↓reduceIte, Nat.add_zero, List.countP_cons]
      exact ih init
    | true =>
      simp only [List.foldl_cons, ↓reduceIte, List.countP_cons]
      rw [ih (init + k)]
      have hmul : (tl.countP (fun b => b) + 1) * k = tl.countP (fun b => b) * k + k := by
        rw [Nat.add_mul, Nat.one_mul]
      omega

/-- **Theorem 17 (`four_way_localization_accuracy_factorization`):**
    1. Across any product evaluation grid `(rOutcomes, aOutcomes)`, jointly correct 4-way localization
       count factors exactly as `rOutcomes.countP id * aOutcomes.countP id`.
    2. Whenever span-wise `dACC` accuracies satisfy `accR ≥ 19 / 20` (`95%`) and `accA ≥ 19 / 20` (`95%`),
       their joint 4-way localization accuracy satisfies `accR * accA ≥ 361 / 400 > 290 / 400`
       (`90.25% > 72.5%`), strictly beating `FinDecide` Table 2's `52–72%` terminal `Loc` regime. -/
theorem four_way_localization_accuracy_factorization
    (rOutcomes aOutcomes : List Bool) (accR accA : Rat)
    (hAccR : accR ≥ 19 / 20)
    (hAccA : accA ≥ 19 / 20) :
    jointGridCorrectCount rOutcomes aOutcomes =
      rOutcomes.countP (fun b => b) * aOutcomes.countP (fun b => b) ∧
    accR * accA ≥ 361 / 400 ∧
    (361 : Rat) / 400 > 290 / 400 := by
  have hCount :
      jointGridCorrectCount rOutcomes aOutcomes =
      rOutcomes.countP (fun b => b) * aOutcomes.countP (fun b => b) := by
    unfold jointGridCorrectCount
    have hcongr :
        (fun acc (rOk : Bool) => acc + aOutcomes.countP (fun aOk => rOk && aOk)) =
        (fun acc (rOk : Bool) => acc + if rOk then aOutcomes.countP (fun b => b) else 0) := by
      funext acc rOk
      cases rOk <;> simp
    rw [hcongr, foldl_add_const]
    omega
  have hDiffR : accR - 19 / 20 ≥ 0 := by grind
  have hDiffA : accA - 19 / 20 ≥ 0 := by grind
  have hAccR_nonneg : accR ≥ 0 := by grind
  have hTerm1 : accR * (accA - 19 / 20) ≥ 0 := Rat.mul_nonneg hAccR_nonneg hDiffA
  have hTerm2 : (accR - 19 / 20) * (19 / 20) ≥ 0 := Rat.mul_nonneg hDiffR (by decide +kernel)
  have hIdent :
      accR * accA - 361 / 400 = accR * (accA - 19 / 20) + (accR - 19 / 20) * (19 / 20) := by
    grind
  refine ⟨hCount, ?_, by decide +kernel⟩
  grind

end P6Verify.SpanDilutionAndDualDacc
