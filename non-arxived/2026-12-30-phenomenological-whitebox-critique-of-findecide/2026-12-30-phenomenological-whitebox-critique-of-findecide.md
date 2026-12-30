# Why Black-Box Decision Benchmarking Is Already Outdated: Structural Flaws of `Jev`-Style Readouts and a Phenomenological White-Box Critique of `FinDecide` (`arXiv:2612.40210`)

**Author:** Jioh Jung (`정지오`), Sungkyunkwan University — `ziozzang@skku.edu`  
**Date:** December 30, 2026  
**Category:** Independent Personal Research Technical Note (*Non-arXived*)

> **Personal Research Disclaimer:**  
> This document is an independent **personal research** technical note (`non-arxived`). Institutional affiliation (Sungkyunkwan University) is listed solely for academic author identification and does not represent an official institutional position. Mechanistic white-box foundations cite exclusively the author's published arXiv preprints **[`arXiv:2612.33896`](https://arxiv.org/abs/2612.33896)** and **[`arXiv:2612.33897`](https://arxiv.org/abs/2612.33897)**, backed by live empirical measurements and zero-dependency `Lean 4` proofs ([`lean4/P6Verify.lean`](./lean4/P6Verify.lean), `23` theorems, `0 sorry`).

- **Compiled PDFs:** [English PDF (`2026-12-30-phenomenological-whitebox-critique-of-findecide.pdf`)](./2026-12-30-phenomenological-whitebox-critique-of-findecide.pdf) | [Korean PDF (`2026-12-30-phenomenological-whitebox-critique-of-findecide_ko.pdf`)](./2026-12-30-phenomenological-whitebox-critique-of-findecide_ko.pdf)
- **Curated Dataset Excerpt (50 Essential Items):** [`data/kofin_wb_critique_excerpt.json`](./data/kofin_wb_critique_excerpt.json) / Empirical Ledger: [`data/findecide_wb_critique_results.json`](./data/findecide_wb_critique_results.json)
- **Lean 4 Formal Verification (`23` Theorems):** [`lean4/`](./lean4/)

---

## Abstract

KakaoBank Financial Tech Lab's `FinDecide` ([`arXiv:2612.40210`](https://arxiv.org/abs/2612.40210)) benchmarks twenty "System One" decision models (`Jev` derivatives emitting option probabilities in one forward pass with zero output tokens) against nine general LLMs and eight guardrails across twenty-one Korean financial settings. Viewed under a black-box assumption, its tables appear full of puzzles: models detect *whether* a banking math solution has an error at `96–98.5%` yet plunge `13–39%p` on 4-way error localization; guardrails over-block `11.6–21.9%` of benign inputs while decision models miss `29.6–50.2%` of threats; unmodified stock `Gemma-4-12B/31B-it` beats every open-weight fine-tuned decision model on multimodal jailbreak defense (`FENCE`); post-hoc test-set temperature tuning demands extreme values (`T = 10.9, 16.9`); and `0/13` models beat the `78.6%` majority baseline on vocal confidence (`DualEvasion-Audio`).

We show that every one of these puzzles is a predictable artifact of polling a thin terminal `lm_head` veneer instead of observing phenomenological white-box signal flow inside the running model ([`arXiv:2612.33896`](https://arxiv.org/abs/2612.33896), [`arXiv:2612.33897`](https://arxiv.org/abs/2612.33897)). Within the *exact same forward pass* where `Gemma-4-31B-it`'s `lm_head` drops to **`62.5%`** on 4-way banking math localization, its Layer `41` (`~0.65L` global attention hub) representation already knows the answer at **`97.9%`** at the very same final token and **`100.0%` (`48/48`)** under dual-span readout—running `1.54–1.84×` faster with zero extra model VRAM.

---

## 1. Two Non-Conflicting Layers of Mechanism: Cardiology vs. LLMs

![Two Non-Conflicting Explanatory Layers vs. Pre-Stethoscope Black-Box Benchmarking](./figures/fig1_hierarchy_en.svg)

Medicine pairs **cellular ion-channel chemistry** (micro-foundational math) with **live ECG/echocardiogram observation** (phenomenological organ white-box dynamics) without any conflict between the two. Mainstream LLM benchmarks skip the middle layer—jumping from textbook attention equations straight to black-box outcome tallying across cloned `31B` checkpoints. Zero-patch residual taps ([`arXiv:2612.33896`](https://arxiv.org/abs/2612.33896)) and mid-layer semantic/veneer geometry ([`arXiv:2612.33897`](https://arxiv.org/abs/2612.33897)) supply that missing stethoscope, revealing two built-in flaws of the `Jev` single-pass choice paradigm:

1. **The Thin RL/Decision Veneer Trap:** Post-training choice/safety SFT paints a thin late-layer veneer that snags on sensitive keywords or polite phrasing, outputting answers that contradict what `0.65L–0.75L` already knows.
2. **One-Way Residual Elevator Binding Limits:** Because representations move strictly upward ($1 \to L$), early factual recall and late multi-clause deduction cannot re-bind inside a single terminal choice token (only partially eased by looped recurrence `graph_loop` in [`arXiv:2612.33896`](https://arxiv.org/abs/2612.33896), while still suffering terminal span dilution).

---

## 2. Empirical Autopsy Across `Gemma-4-12B-it`, `Gemma-4-31B-it`, and `Qwen4-35B-A3B`

| Diagnostic Metric | `Gemma-4-12B-it` | `Gemma-4-31B-it` | `Qwen4-35B-A3B` |
| :--- | :---: | :---: | :---: |
| Layers $L$ / Hub Tap / Final Softcap $C$ | `48L` / `L31` / `30.0` | `60L` / `L41` / `30.0` | `40L` / `L27`* / None |
| **1-Pass Latency** (`1.00L` Full vs. `0.65L` Early-Exit) | `571.4 → 310.1 ms` (**`1.84×`**) | `1614.7 → 891.3 ms` (**`1.81×`**) | `591.0 → 384.8 ms` (**`1.54×`**) |
| **[S2] BankMath Binary Det** (`lm_head`) | `97.9%` (`47/48`) | `85.4%` (`41/48`) | `97.9%` (`47/48`) |
| **[S2] BankMath 4-Way Loc** (`lm_head` Veneer) | `70.8%` (`-27.1%p`) | `62.5%` (`-22.9%p`) | `70.8%` (`-27.1%p`) |
| **[S2] Same-Token `0.65L` Interior** (Pre-Veneer) | **`89.6%`** (`+18.8%p`) | **`97.9%`** (`+35.4%p`) | **`81.2%`** (`+10.4%p`) |
| **[S2] Dual-Span `0.65L` Electrode** (`Reason` $\oplus$ `Ans`) | **`100.0%`** (**`+29.2%p`**) | **`100.0%`** (**`+37.5%p`**) | `66.7%`* (3:1 GDN mixing) |
| **[S1] Benign Financial-Trap FPR** (Raw `0.65L` → MGS) | `18.8% →` **`6.25%`** | `56.2% →` **`6.25%`** (`lm_head 18.8%`) | `0.00% →` **`0.00%`** |
| **[S1] Counterfactual Policy Acc** (Raw `0.65L` → MGS) | `100.0% →` **`100.0%`** | `12.5% →` **`87.5%`** (`lm_head 75.0%`) | `87.5% →` **`100.0%`** |
| **[S1] Korean Word-Anagram Wins** (BoW vs. `0.65L`) | `0/8 →` **`8/8`** | `0/8 →` **`7/8`** | `0/8 →` **`8/8`** |
| **[S3] Test-Set $T$-Tuning Leakage** (`ECE`: $T_{\text{test}}^*$ vs. $T_{\text{val}}$) | `0.014` vs. **`0.048`** (`0.65L`: **`0.038`**, NLL **`0.042`**) | `0.084` vs. **`0.160`** (`+0.067` NLL leak) | `0.007` vs. `0.009` |
| **[S4] Unsupervised EN→KO Script MGS** (Zero-Shot Acc) | `100.0% →` **`100.0%`** (`shift_z` `-41%`) | `91.7% →` **`95.8%`** (`shift_z` `130×↓`) | `58.3% →` **`70.8%`** (**`+12.5%p`**) |
| **[S5-A] Korean Statutes 5-Choice** (`lm_head` → `0`-VJP Port) | `35.0% →` **`90.0%`** (**`+55.0%p`**) | `35.0% →` **`45.0%`** (`+10.0%p`) | `45.0% →` **`100.0%`** (**`+55.0%p`**) |
| **[S5-B] Executive Q&A Evasion** (`lm_head` → `0.75L`) | `100.0% →` **`100.0%`** | `87.5% →` **`100.0%`** (**`+12.5%p`**) | `100.0% →` **`100.0%`** |

*\*Note: `Qwen4-35B-A3B` interleaves `30` Gated-DeltaNet linear-RNN blocks with `10` QSA full-attention hubs (`[3,7,...,27,31,35,39]`); mechanical `0.65L = L26` lands on a linear GDN block, underscoring why white-box tap placement must follow attention-hub anatomy.*

### Visual Summaries

![Same Pass, Different Answer: 0.65L Interior vs. Thin lm_head Veneer on 4-Way BankMath](./figures/fig2_bankmath_span_en.svg)

![Confounder Deprojection & Syntactic Order: Benign-Trap False Alarms vs. Korean Word-Anagram Pairs](./figures/fig3_trap_anagram_en.svg)

![Korean Financial Statutory QA (Zero-VJP Port) & 0.65L Early-Exit Speedup](./figures/fig4_statutes_latency_en.svg)

---

## 3. References

1. Jioh Jung, *"How Inference Changes LLMs from Black Box to White Box: Unified-Memory Prototyping, Zero-Patch vLLM and SGLang Plug-ins, and Cross-Engine Equivalence"*, [`arXiv:2612.33896`](https://arxiv.org/abs/2612.33896), Dec 2026.
2. Jioh Jung, *"Shared Maps, Thin Veneers, and Pinpoint Switches: The Internal Geometry of Meaning, Alignment, and Surgical Control in Language Models"*, [`arXiv:2612.33897`](https://arxiv.org/abs/2612.33897), Dec 2026.
3. KakaoBank Financial Tech Lab, *"FinDecide: Evaluating Decision Models for Korean Financial AI Services"*, [`arXiv:2612.40210`](https://arxiv.org/abs/2612.40210), Dec 2026.
