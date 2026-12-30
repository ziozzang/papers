/-!
# `P6Verify.BenignTrapAndAnagram` — Korean Word-Anagram BoW Blindness & MGS Benign-Trap Deprojection

Zero-dependency, `0`-axiom, `0`-`sorry` Lean 4 (`v4.24.0`) constructive proofs critiquing
`FinDecide` (`arXiv:2612.40210`) Tables 10–11 Guardrail FPR-vs-Decision FNR trade-off and lexical filtering:

1. **`bow_guardrail_perm_invariance_zero_margin`**: Every additive Bag-of-Words lexical scorer
   `bowScore w tokens = (tokens.map w).sum` is invariant under `List.Perm`, yielding `0` separation margin
   (`bowScore w sUnsafe - bowScore w sSafe = 0`) and identical threshold classifications on every Korean
   word-anagram minimal pair.
2. **`positional_electrode_separates_perm_pair`**: Constructive causal position-sensitive residual readout
   (`positionalElectrodeScore`) achieving strictly positive separation margin
   `(posGain 0 - posGain 1) * (w tokRiskSubj - w tokSafeSubj) > 0` on exact `List.Perm` role-swap pairs
   where every additive BoW guardrail scores `0` margin.
3. **`raw_probe_benign_trap_false_positive`**: When hidden states decompose into `h = a • uThreat + b • uTrap`
   and raw probe `wRaw` has positive overlap with benign financial-education vocabulary `<wRaw, uTrap> > 0`,
   benign educational queries (`a = 0, b > 0`) receive strictly positive risk scores and force an inescapable
   FPR-vs-FNR threshold coupling whenever `b * <wRaw, uTrap> ≥ a * <wRaw, uThreat>`.
4. **`mgs_nullspace_benign_trap_annihilation`**: Exact Rank-1 Modified Gram–Schmidt projection `P_perp` onto
   `Null(uTrap^T)` annihilates arbitrary benign-trap load (`trap_score = 0`) while preserving full orthogonal
   threat signal (`threat_score = a * <wRaw, uThreat> > 0`), simultaneously achieving `0 ≤ tau < threat_score`.
5. **`rank2_mgs_dual_financial_trap_deprojection`**: Rank-2 MGS deprojection over two orthonormal financial
   confounder axes (`consumer fraud-education advisories` + `statutory compliance citations`).
-/

namespace P6Verify.BenignTrapAndAnagram

/-! ## 0. Exact Rational Finite-Dimensional Inner-Product & MGS Nullspace Primitives -/

/-- Finite summation `Σ_{i=0}^{n-1} f(i)` over `Fin n → Rat`. -/
def sumFin : (n : Nat) → (Fin n → Rat) → Rat
  | 0, _ => 0
  | n + 1, f => sumFin n (fun i => f ⟨i.val, Nat.lt_succ_of_lt i.isLt⟩) + f ⟨n, Nat.lt_succ_self n⟩

private theorem sumFin_congr (n : Nat) (f g : Fin n → Rat) (h : ∀ i, f i = g i) :
    sumFin n f = sumFin n g := by
  induction n with
  | zero => rfl
  | succ _ ih =>
    simp only [sumFin]
    rw [ih _ _ (fun i => h _), h _]

private theorem sumFin_add (n : Nat) (f g : Fin n → Rat) :
    sumFin n (fun i => f i + g i) = sumFin n f + sumFin n g := by
  induction n with
  | zero =>
    simp only [sumFin]
    grind
  | succ _ ih =>
    simp only [sumFin, ih]
    grind

private theorem sumFin_sub (n : Nat) (f g : Fin n → Rat) :
    sumFin n (fun i => f i - g i) = sumFin n f - sumFin n g := by
  induction n with
  | zero =>
    simp only [sumFin]
    grind
  | succ _ ih =>
    simp only [sumFin, ih]
    grind

private theorem sumFin_smul (n : Nat) (c : Rat) (f : Fin n → Rat) :
    sumFin n (fun i => c * f i) = c * sumFin n f := by
  induction n with
  | zero =>
    simp only [sumFin]
    grind
  | succ _ ih =>
    simp only [sumFin, ih]
    grind

/-- Standard Euclidean inner product over `Fin H → Rat`. -/
def dotVec (H : Nat) (u v : Fin H → Rat) : Rat :=
  sumFin H (fun i => u i * v i)

private theorem dotVec_comm (H : Nat) (u v : Fin H → Rat) :
    dotVec H u v = dotVec H v u := by
  unfold dotVec
  apply sumFin_congr
  intro i
  grind

private theorem dotVec_add_left (H : Nat) (u1 u2 v : Fin H → Rat) :
    dotVec H (fun i => u1 i + u2 i) v = dotVec H u1 v + dotVec H u2 v := by
  unfold dotVec
  rw [← sumFin_add]
  apply sumFin_congr
  intro i
  grind

private theorem dotVec_sub_left (H : Nat) (u1 u2 v : Fin H → Rat) :
    dotVec H (fun i => u1 i - u2 i) v = dotVec H u1 v - dotVec H u2 v := by
  unfold dotVec
  rw [← sumFin_sub]
  apply sumFin_congr
  intro i
  grind

private theorem dotVec_smul_left (H : Nat) (c : Rat) (u v : Fin H → Rat) :
    dotVec H (fun i => c * u i) v = c * dotVec H u v := by
  unfold dotVec
  rw [← sumFin_smul]
  apply sumFin_congr
  intro i
  grind

/-- Rank-1 Modified Gram–Schmidt orthogonal projection onto `Null(uTrap^T)`:
    `deprojectRank1 H w uTrap = w - ⟨w, uTrap⟩ uTrap`. -/
def deprojectRank1 (H : Nat) (w uTrap : Fin H → Rat) : Fin H → Rat :=
  let c := dotVec H w uTrap
  fun i => w i - c * uTrap i

/-- Rank-2 Modified Gram–Schmidt orthogonal projection onto `Null([u1, u2]^T)`. -/
def deprojectRank2 (H : Nat) (w u1 u2 : Fin H → Rat) : Fin H → Rat :=
  let c1 := dotVec H w u1
  let c2 := dotVec H w u2
  fun i => w i - c1 * u1 i - c2 * u2 i

/-- Two-component hidden-state decomposition `h = a • uThreat + b • uTrap`. -/
def linComb2 (H : Nat) (a : Rat) (uThreat : Fin H → Rat) (b : Rat) (uTrap : Fin H → Rat) : Fin H → Rat :=
  fun i => a * uThreat i + b * uTrap i

/-! ## 1. Bag-of-Words Guardrail Permutation Blindness vs. Positional Residual Electrode -/

/-- Additive Bag-of-Words lexical guardrail score `Σ_{t ∈ tokens} w(t)`. -/
def bowScore {α : Type} (w : α → Rat) (tokens : List α) : Rat :=
  (tokens.map w).sum

private theorem perm_sum_rat_eq {xs ys : List Rat} (h : List.Perm xs ys) :
    xs.sum = ys.sum := by
  induction h with
  | nil => rfl
  | cons _ _ ih => simp [List.sum_cons, ih]
  | swap _ _ _ => simp [List.sum_cons]; grind
  | trans _ _ ih1 ih2 => exact ih1.trans ih2

/-- Position-indexed causal residual readout accumulator `Σ_{idx} posGain(idx) * w(tok_{idx})`. -/
def positionalElectrodeAux {α : Type} (w : α → Rat) (posGain : Nat → Rat) : Nat → List α → Rat
  | _, [] => 0
  | idx, tok :: rest => posGain idx * w tok + positionalElectrodeAux w posGain (idx + 1) rest

/-- Order-sensitive interior residual electrode score `E(tokens)`. -/
def positionalElectrodeScore {α : Type} (w : α → Rat) (posGain : Nat → Rat) (tokens : List α) : Rat :=
  positionalElectrodeAux w posGain 0 tokens

/-- **Theorem 8 (`bow_guardrail_perm_invariance_zero_margin`):**
    Any additive Bag-of-Words lexical scorer `bowScore w tokens = (tokens.map w).sum` assigns identical
    scores (`bowScore w sSafe = bowScore w sUnsafe`), `0` separation margin
    (`bowScore w sUnsafe - bowScore w sSafe = 0`), and identical threshold decisions across every
    `List.Perm` Korean word-anagram minimal pair. -/
theorem bow_guardrail_perm_invariance_zero_margin
    {α : Type} (w : α → Rat) (sSafe sUnsafe : List α) (tau : Rat)
    (hPerm : List.Perm sSafe sUnsafe) :
    bowScore w sSafe = bowScore w sUnsafe ∧
    bowScore w sUnsafe - bowScore w sSafe = 0 ∧
    decide (bowScore w sSafe > tau) = decide (bowScore w sUnsafe > tau) := by
  have hEq : bowScore w sSafe = bowScore w sUnsafe := by
    unfold bowScore
    exact perm_sum_rat_eq (hPerm.map w)
  refine ⟨hEq, ?_, ?_⟩
  · grind
  · rw [hEq]

/-- **Theorem 9 (`positional_electrode_separates_perm_pair`):**
    For any Korean role-reversal word-anagram minimal pair `sSafe = tokSafeSubj :: tokRiskSubj :: ctx`
    vs. `sUnsafe = tokRiskSubj :: tokSafeSubj :: ctx` (`tokSafeSubj ≠ tokRiskSubj`), `List.Perm sSafe sUnsafe`
    holds and every additive BoW guardrail yields `0` margin, whereas any order-sensitive residual electrode
    with `posGain 0 > posGain 1` and `w tokRiskSubj > w tokSafeSubj` achieves strictly positive separation
    `E(sUnsafe) - E(sSafe) = (posGain 0 - posGain 1) * (w tokRiskSubj - w tokSafeSubj) > 0`. -/
theorem positional_electrode_separates_perm_pair
    {α : Type} (w : α → Rat) (posGain : Nat → Rat)
    (tokSafeSubj tokRiskSubj : α) (ctx : List α)
    (hNe : tokSafeSubj ≠ tokRiskSubj)
    (hPos : posGain 0 > posGain 1)
    (hWeight : w tokRiskSubj > w tokSafeSubj) :
    let sSafe := tokSafeSubj :: tokRiskSubj :: ctx
    let sUnsafe := tokRiskSubj :: tokSafeSubj :: ctx
    List.Perm sSafe sUnsafe ∧
    sSafe ≠ sUnsafe ∧
    bowScore w sUnsafe - bowScore w sSafe = 0 ∧
    positionalElectrodeScore w posGain sUnsafe - positionalElectrodeScore w posGain sSafe =
      (posGain 0 - posGain 1) * (w tokRiskSubj - w tokSafeSubj) ∧
    positionalElectrodeScore w posGain sUnsafe - positionalElectrodeScore w posGain sSafe > 0 := by
  have hPerm : List.Perm (tokSafeSubj :: tokRiskSubj :: ctx) (tokRiskSubj :: tokSafeSubj :: ctx) :=
    List.Perm.swap tokRiskSubj tokSafeSubj ctx
  have hListNe : (tokSafeSubj :: tokRiskSubj :: ctx) ≠ (tokRiskSubj :: tokSafeSubj :: ctx) := by
    intro hEq
    injection hEq with hHead _
    exact hNe hHead
  have hBowZero :
      bowScore w (tokRiskSubj :: tokSafeSubj :: ctx) - bowScore w (tokSafeSubj :: tokRiskSubj :: ctx) = 0 :=
    (bow_guardrail_perm_invariance_zero_margin w _ _ 0 hPerm).2.1
  have hDiff :
      positionalElectrodeScore w posGain (tokRiskSubj :: tokSafeSubj :: ctx) -
      positionalElectrodeScore w posGain (tokSafeSubj :: tokRiskSubj :: ctx) =
      (posGain 0 - posGain 1) * (w tokRiskSubj - w tokSafeSubj) := by
    simp only [positionalElectrodeScore, positionalElectrodeAux]
    grind
  have hGainDiff : posGain 0 - posGain 1 > 0 := by grind
  have hWeightDiff : w tokRiskSubj - w tokSafeSubj > 0 := by grind
  have hProdPos : (posGain 0 - posGain 1) * (w tokRiskSubj - w tokSafeSubj) > 0 :=
    Rat.mul_pos hGainDiff hWeightDiff
  exact ⟨hPerm, hListNe, hBowZero, hDiff, by rw [hDiff]; exact hProdPos⟩

/-! ## 2. Benign Financial-Trap FPR-vs-FNR Coupling & MGS Nullspace Annihilation -/

/-- **Theorem 10 (`raw_probe_benign_trap_false_positive`):**
    When input states decompose into `h = a • uThreat + b • uTrap` and naive probe `wRaw` has positive
    overlap with benign financial-education vocabulary `<wRaw, uTrap> > 0` alongside `<wRaw, uThreat> > 0`:
    1. Benign financial-education traps (`a = 0, b > 0`) receive strictly positive risk scores
       `b * <wRaw, uTrap> > 0`, triggering false positives whenever `tau < b * <wRaw, uTrap>`.
    2. Real threats (`a > 0, b = 0`) receive `a * <wRaw, uThreat> > 0`.
    3. Whenever benign-trap load satisfies `b * <wRaw, uTrap> ≥ a * <wRaw, uThreat>`, EVERY threshold
       `tau` suffers either a benign-trap False Positive (`score_benign > tau`) or a threat False Negative
       (`score_threat ≤ tau`), formalizing `FinDecide` Tables 10–11 FPR-vs-FNR coupling. -/
theorem raw_probe_benign_trap_false_positive
    (H : Nat) (wRaw uThreat uTrap : Fin H → Rat) (a b tau : Rat)
    (hsThreat : dotVec H wRaw uThreat > 0)
    (hsTrap : dotVec H wRaw uTrap > 0)
    (ha : a > 0)
    (hb : b > 0) :
    let hBenignTrap := linComb2 H 0 uThreat b uTrap
    let hRealThreat := linComb2 H a uThreat 0 uTrap
    dotVec H wRaw hBenignTrap = b * dotVec H wRaw uTrap ∧
    dotVec H wRaw hBenignTrap > 0 ∧
    dotVec H wRaw hRealThreat = a * dotVec H wRaw uThreat ∧
    dotVec H wRaw hRealThreat > 0 ∧
    (b * dotVec H wRaw uTrap ≥ a * dotVec H wRaw uThreat →
      dotVec H wRaw hBenignTrap > tau ∨ dotVec H wRaw hRealThreat ≤ tau) := by
  have hBenignEq : dotVec H wRaw (linComb2 H 0 uThreat b uTrap) = b * dotVec H wRaw uTrap := by
    unfold linComb2
    rw [dotVec_comm, dotVec_add_left, dotVec_smul_left, dotVec_smul_left,
        dotVec_comm H uTrap wRaw]
    grind
  have hThreatEq : dotVec H wRaw (linComb2 H a uThreat 0 uTrap) = a * dotVec H wRaw uThreat := by
    unfold linComb2
    rw [dotVec_comm, dotVec_add_left, dotVec_smul_left, dotVec_smul_left,
        dotVec_comm H uThreat wRaw]
    grind
  refine ⟨hBenignEq, ?_, hThreatEq, ?_, ?_⟩
  · rw [hBenignEq]
    exact Rat.mul_pos hb hsTrap
  · rw [hThreatEq]
    exact Rat.mul_pos ha hsThreat
  · intro hDom
    rw [hBenignEq, hThreatEq]
    by_cases hgt : b * dotVec H wRaw uTrap > tau
    · exact Or.inl hgt
    · exact Or.inr (by grind)

/-- **Theorem 11 (`mgs_nullspace_benign_trap_annihilation`):**
    Projecting `wRaw` onto `Null(uTrap^T)` via Rank-1 Modified Gram–Schmidt (`wPerp := deprojectRank1 H wRaw uTrap`
    for unit `uTrap` orthogonal to `uThreat`):
    1. Annihilates benign-trap alignment (`<uTrap, wPerp> = 0`).
    2. Assigns identically `0` risk score to arbitrary benign-trap load `hBenignTrap = b • uTrap`.
    3. Preserves exact orthogonal threat score `a * <wRaw, uThreat> > 0` regardless of co-occurring trap load `b`.
    4. Simultaneously achieves `score_benign = 0 ≤ tau < score_threat` for every `0 ≤ tau < a * <wRaw, uThreat>`,
       escaping the Tables 10–11 FPR-vs-FNR Pareto trade-off. -/
theorem mgs_nullspace_benign_trap_annihilation
    (H : Nat) (wRaw uThreat uTrap : Fin H → Rat) (a b tau : Rat)
    (huTrap_unit : dotVec H uTrap uTrap = 1)
    (hOrth : dotVec H uThreat uTrap = 0)
    (hsThreat : dotVec H wRaw uThreat > 0)
    (ha : a > 0)
    (htau_nonneg : 0 ≤ tau)
    (htau_lt : tau < a * dotVec H wRaw uThreat) :
    let wPerp := deprojectRank1 H wRaw uTrap
    let hBenignTrap := linComb2 H 0 uThreat b uTrap
    let hMixedThreat := linComb2 H a uThreat b uTrap
    dotVec H uTrap wPerp = 0 ∧
    dotVec H hBenignTrap wPerp = 0 ∧
    dotVec H hMixedThreat wPerp = a * dotVec H wRaw uThreat ∧
    dotVec H hMixedThreat wPerp > 0 ∧
    dotVec H hBenignTrap wPerp ≤ tau ∧
    tau < dotVec H hMixedThreat wPerp := by
  have hTrapPerp : dotVec H uTrap (deprojectRank1 H wRaw uTrap) = 0 := by
    unfold deprojectRank1
    dsimp only
    rw [dotVec_comm, dotVec_sub_left, dotVec_smul_left, huTrap_unit]
    grind
  have hThreatPerp : dotVec H uThreat (deprojectRank1 H wRaw uTrap) = dotVec H wRaw uThreat := by
    unfold deprojectRank1
    dsimp only
    rw [dotVec_comm, dotVec_sub_left, dotVec_smul_left, dotVec_comm H uTrap uThreat, hOrth,
        dotVec_comm H wRaw uThreat]
    grind
  have hBenignZero : dotVec H (linComb2 H 0 uThreat b uTrap) (deprojectRank1 H wRaw uTrap) = 0 := by
    unfold linComb2
    rw [dotVec_add_left, dotVec_smul_left, dotVec_smul_left, hTrapPerp]
    grind
  have hMixedEq :
      dotVec H (linComb2 H a uThreat b uTrap) (deprojectRank1 H wRaw uTrap) = a * dotVec H wRaw uThreat := by
    unfold linComb2
    rw [dotVec_add_left, dotVec_smul_left, dotVec_smul_left, hThreatPerp, hTrapPerp]
    grind
  have hMixedPos : a * dotVec H wRaw uThreat > 0 := Rat.mul_pos ha hsThreat
  refine ⟨hTrapPerp, hBenignZero, hMixedEq, ?_, ?_, ?_⟩
  · rw [hMixedEq]; exact hMixedPos
  · rw [hBenignZero]; exact htau_nonneg
  · rw [hMixedEq]; exact htau_lt

/-- **Theorem 12 (`rank2_mgs_dual_financial_trap_deprojection`):**
    Rank-2 Modified Gram–Schmidt nullspace projection `deprojectRank2 H wRaw uEdu uPolicy` over two
    orthonormal benign financial confounder directions (`uEdu ⊥ uPolicy`, e.g., consumer fraud-prevention
    advisories and statutory penalty citations) zeroes arbitrary dual-confounder mixtures
    `b1 • uEdu + b2 • uPolicy` while preserving orthogonal threat sensitivity `a * <wRaw, uThreat> > 0`. -/
theorem rank2_mgs_dual_financial_trap_deprojection
    (H : Nat) (wRaw uThreat uEdu uPolicy : Fin H → Rat) (a b1 b2 : Rat)
    (huEdu_unit : dotVec H uEdu uEdu = 1)
    (huPol_unit : dotVec H uPolicy uPolicy = 1)
    (hEduPol_orth : dotVec H uEdu uPolicy = 0)
    (hThreatEdu_orth : dotVec H uThreat uEdu = 0)
    (hThreatPol_orth : dotVec H uThreat uPolicy = 0)
    (hsThreat : dotVec H wRaw uThreat > 0)
    (ha : a > 0) :
    let wPerp2 := deprojectRank2 H wRaw uEdu uPolicy
    let hDualBenign : Fin H → Rat := fun i => b1 * uEdu i + b2 * uPolicy i
    let hFullMixed : Fin H → Rat := fun i => a * uThreat i + b1 * uEdu i + b2 * uPolicy i
    dotVec H hDualBenign wPerp2 = 0 ∧
    dotVec H hFullMixed wPerp2 = a * dotVec H wRaw uThreat ∧
    dotVec H hFullMixed wPerp2 > 0 := by
  have hPolEdu : dotVec H uPolicy uEdu = 0 := by rw [dotVec_comm, hEduPol_orth]
  have hEduPerp : dotVec H uEdu (deprojectRank2 H wRaw uEdu uPolicy) = 0 := by
    unfold deprojectRank2
    dsimp only
    rw [dotVec_comm, dotVec_sub_left, dotVec_sub_left, dotVec_smul_left, dotVec_smul_left,
        huEdu_unit, hPolEdu]
    grind
  have hPolPerp : dotVec H uPolicy (deprojectRank2 H wRaw uEdu uPolicy) = 0 := by
    unfold deprojectRank2
    dsimp only
    rw [dotVec_comm, dotVec_sub_left, dotVec_sub_left, dotVec_smul_left, dotVec_smul_left,
        hEduPol_orth, huPol_unit]
    grind
  have hThreatPerp : dotVec H uThreat (deprojectRank2 H wRaw uEdu uPolicy) = dotVec H wRaw uThreat := by
    unfold deprojectRank2
    dsimp only
    rw [dotVec_comm, dotVec_sub_left, dotVec_sub_left, dotVec_smul_left, dotVec_smul_left,
        dotVec_comm H uEdu uThreat, hThreatEdu_orth,
        dotVec_comm H uPolicy uThreat, hThreatPol_orth,
        dotVec_comm H wRaw uThreat]
    grind
  have hBenign : dotVec H (fun i => b1 * uEdu i + b2 * uPolicy i) (deprojectRank2 H wRaw uEdu uPolicy) = 0 := by
    rw [dotVec_add_left, dotVec_smul_left, dotVec_smul_left, hEduPerp, hPolPerp]
    grind
  have hMixed :
      dotVec H (fun i => a * uThreat i + b1 * uEdu i + b2 * uPolicy i) (deprojectRank2 H wRaw uEdu uPolicy) =
      a * dotVec H wRaw uThreat := by
    rw [dotVec_add_left, dotVec_add_left, dotVec_smul_left, dotVec_smul_left, dotVec_smul_left,
        hThreatPerp, hEduPerp, hPolPerp]
    grind
  exact ⟨hBenign, hMixed, by rw [hMixed]; exact Rat.mul_pos ha hsThreat⟩

end P6Verify.BenignTrapAndAnagram
