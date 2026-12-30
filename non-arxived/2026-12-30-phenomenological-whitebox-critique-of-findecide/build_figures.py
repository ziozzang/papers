#!/usr/bin/env python3
"""
Deterministic stdlib-only (`python3 -I`) vector figure generator for:
  Why Black-Box Decision Benchmarking Is Already Outdated:
  A Phenomenological White-Box Critique of FinDecide (arXiv:2612.40210)

Reads live hardware receipts from `data/findecide_wb_critique_results.json`
and generates:
  1. Native LaTeX TikZ vector figures (`figures/fig1..4_en.tikz`, `figures/fig1..4_ko.tikz`)
     for crisp zero-raster compilation in `pdflatex` (EN) and `xelatex` (KO).
  2. Standalone high-contrast SVG vector charts (`figures/fig1..4_en.svg`, `figures/fig1..4_ko.svg`)
     for direct rendering in GitHub Markdown (`.md` / `_ko.md`).
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
RESULTS_PATH = os.path.join(HERE, "data", "findecide_wb_critique_results.json")
FIG_DIR = os.path.join(HERE, "figures")


def esc_svg(s: str) -> str:
    return (
        s.replace("&", "&amp;")
        .replace("<", "&lt;")
        .replace(">", "&gt;")
        .replace('"', "&quot;")
    )


def model_short_label(model_id: str) -> str:
    m = model_id.lower()
    if "12b" in m:
        return "Gemma-4-12B-it"
    if "31b" in m:
        return "Gemma-4-31B-it"
    if "qwen4" in m:
        return "Qwen4-35B-A3B"
    return model_id


def write_text(path: str, content: str) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(content)


def build_fig1_hierarchy() -> None:
    # Standalone SVG (EN & KO) + TikZ (EN & KO)
    for lang in ("en", "ko"):
        if lang == "en":
            title = "Two Non-Conflicting Layers of Mechanism vs. Pre-Stethoscope Black-Box Benchmarking"
            col_l = "Medicine & Cardiology (Established 2-Layer Science)"
            col_r = "Large Language Models (Filling the Missing Middle Layer)"
            b1_l_t = "1. Micro-Foundational Layer (Cellular & Chemical)"
            b1_l_d = "Na+/K+/Ca2+ ion channels, ATP chemistry, sarcomere fibers"
            b2_l_t = "2. Phenomenological White-Box Layer (Live Organ ECG)"
            b2_l_d = "ECG electrodes & ultrasound watch rhythm, valves & blood flow live"
            b3_l_t = "Outdated: Pure Symptom Trial-and-Error (No Stethoscope)"
            b3_l_d = "Testing 20 pills & counting stair-dizziness without opening the chest"

            b1_r_t = "1. Micro-Foundational Layer (Textbook Math)"
            b1_r_d = "QK^T/sqrt(d_k) attention, RoPE rotations, SwiGLU & backprop"
            b2_r_t = "2. Phenomenological White-Box (arXiv:2612.33896, 2612.33897)"
            b2_r_d = "0.65L residual electrodes read semantic maps, span errors & MGS nullspaces (0 extra VRAM)"
            b3_r_t = "Outdated: Black-Box Decision Benchmarking (FinDecide, 2612.40210)"
            b3_r_d = "Cloning 20 full 31B checkpoints (+62 GB VRAM) & tallying final A/B/C/D surface letters"
            harmony = "Non-conflicting complementary layers (Micro math <-> Live internal organ dynamics)"
            outdated_note = "Why puzzles appear: reading only final lm_head letters hides span dilution & 30*tanh(z/30) ceiling"
        else:
            title = "충돌하지 않는 두 과학적 설명 계층(근원 미시 vs 현상 화이트박스)과 청진기 이전의 블랙박스 평가"
            col_l = "의학·심장생리학 (이미 확립된 이원 설명 체계)"
            col_r = "대규모 언어 모델 (비어 있던 현상학적 중간 계층의 복원)"
            b1_l_t = "1. 근원적 미시 계층 (세포·이온·화학 매커니즘)"
            b1_l_d = "Na+/K+/Ca2+ 이온 채널, 심근 수축 단백질, 활동전위 화학 반응"
            b2_l_t = "2. 현상학적 화이트박스 계층 (심전도·초음파 실시간 관측)"
            b2_l_d = "전극(ECG)과 초음파로 박동 리듬·판막 개폐·혈류 흐름을 실시간 해부"
            b3_l_t = "낡은 방식: 청진기 없는 표면 증상 시행착오"
            b3_l_d = "내부 신호 관측 없이 약 20종을 먹여보고 숨찬 횟수만 집계"

            b1_r_t = "1. 근원적 미시 계층 (교과서 수식 매커니즘)"
            b1_r_d = "QK^T/sqrt(d_k) 어텐션 행렬곱, RoPE 회전, SwiGLU 및 역전파 수식"
            b2_r_t = "2. 현상학적 화이트박스 계층 (arXiv:2612.33896, 2612.33897)"
            b2_r_d = "0.65L 내부 전극으로 의미 지도·구간별 오류·문맥 직교 분리 실시간 판독 (추가 모델 VRAM 0)"
            b3_r_t = "낡은 방식: 블랙박스 결정 벤치마크 (FinDecide, 2612.40210)"
            b3_r_d = "31B 모델 20종 복제 튜닝(+62 GB VRAM) 후 맨 끝 A/B/C/D 글자 확률만 표면 집계"
            harmony = "상호 보완·비충돌 계층 (미시 수식 원리 <-> 실행 중 내부 회로·신호 흐름 관측)"
            outdated_note = "표면 글자(lm_head)만 읽을 때 생기는 착시: 구간 희석, 어휘 함정, 30*tanh(z/30) 천장 왜곡"

        svg = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 960 440" width="960" height="440" font-family="-apple-system,BlinkMacSystemFont,'Apple SD Gothic Neo','Noto Sans KR',sans-serif">
  <rect width="960" height="440" fill="#FFFFFF"/>
  <text x="480" y="34" text-anchor="middle" font-size="16.5" font-weight="700" fill="#1A1A1A">{esc_svg(title)}</text>

  <!-- Column headers -->
  <rect x="36" y="54" width="424" height="34" rx="6" fill="#EEF3F8" stroke="#0072B2" stroke-width="1.2"/>
  <text x="248" y="76" text-anchor="middle" font-size="13.5" font-weight="700" fill="#0072B2">{esc_svg(col_l)}</text>

  <rect x="500" y="54" width="424" height="34" rx="6" fill="#EEF7F4" stroke="#009E73" stroke-width="1.2"/>
  <text x="712" y="76" text-anchor="middle" font-size="13.5" font-weight="700" fill="#009E73">{esc_svg(col_r)}</text>

  <!-- Layer 1 -->
  <rect x="36" y="104" width="424" height="76" rx="8" fill="#F8FAFC" stroke="#64748B" stroke-width="1.3"/>
  <text x="54" y="130" font-size="13.5" font-weight="700" fill="#1E293B">{esc_svg(b1_l_t)}</text>
  <text x="54" y="156" font-size="12" fill="#475569">{esc_svg(b1_l_d)}</text>

  <rect x="500" y="104" width="424" height="76" rx="8" fill="#F8FAFC" stroke="#64748B" stroke-width="1.3"/>
  <text x="518" y="130" font-size="13.5" font-weight="700" fill="#1E293B">{esc_svg(b1_r_t)}</text>
  <text x="518" y="156" font-size="12" fill="#475569">{esc_svg(b1_r_d)}</text>

  <!-- Harmony banner -->
  <rect x="140" y="189" width="680" height="24" rx="12" fill="#E6F4EA" stroke="#009E73" stroke-width="1"/>
  <text x="480" y="205" text-anchor="middle" font-size="11.5" font-weight="700" fill="#006B4E">{esc_svg(harmony)}</text>

  <!-- Layer 2 (Highlighted White-Box) -->
  <rect x="36" y="222" width="424" height="84" rx="8" fill="#EBF5FF" stroke="#0072B2" stroke-width="2.2"/>
  <text x="54" y="249" font-size="13.5" font-weight="700" fill="#005587">{esc_svg(b2_l_t)}</text>
  <text x="54" y="276" font-size="12" fill="#1E3A5F">{esc_svg(b2_l_d)}</text>

  <rect x="500" y="222" width="424" height="84" rx="8" fill="#E6F7F1" stroke="#009E73" stroke-width="2.2"/>
  <text x="518" y="249" font-size="13.5" font-weight="700" fill="#006B4E">{esc_svg(b2_r_t)}</text>
  <text x="518" y="276" font-size="11.6" fill="#134E3A">{esc_svg(b2_r_d)}</text>

  <!-- Layer 3 (Outdated Black-Box) -->
  <rect x="36" y="324" width="424" height="76" rx="8" fill="#FFF5F0" stroke="#D55E00" stroke-width="1.5" stroke-dasharray="6,4"/>
  <text x="54" y="350" font-size="13" font-weight="700" fill="#B34700">{esc_svg(b3_l_t)}</text>
  <text x="54" y="375" font-size="11.6" fill="#6B2D00">{esc_svg(b3_l_d)}</text>

  <rect x="500" y="324" width="424" height="76" rx="8" fill="#FFF5F0" stroke="#D55E00" stroke-width="1.5" stroke-dasharray="6,4"/>
  <text x="518" y="350" font-size="13" font-weight="700" fill="#B34700">{esc_svg(b3_r_t)}</text>
  <text x="518" y="375" font-size="11.4" fill="#6B2D00">{esc_svg(b3_r_d)}</text>

  <text x="480" y="424" text-anchor="middle" font-size="11.5" font-weight="600" fill="#B34700">{esc_svg(outdated_note)}</text>
</svg>
"""
        write_text(os.path.join(FIG_DIR, f"fig1_hierarchy_{lang}.svg"), svg)

        if lang == "en":
            tikz = r"""\begin{tikzpicture}[font=\small, >=Latex]
  \tikzstyle{hdrL}=[draw=blueA, fill=blueA!8, rounded corners=3pt, minimum width=7.1cm, minimum height=0.68cm, align=center, font=\small\bfseries, text=blueA]
  \tikzstyle{hdrR}=[draw=tealA, fill=tealA!8, rounded corners=3pt, minimum width=7.1cm, minimum height=0.68cm, align=center, font=\small\bfseries, text=tealA]
  \tikzstyle{boxMicro}=[draw=muted, fill=tintBg, rounded corners=4pt, text width=6.75cm, inner sep=5.5pt, align=left]
  \tikzstyle{boxWB1}=[draw=blueA, line width=1.1pt, fill=blueA!7, rounded corners=4pt, text width=6.75cm, inner sep=5.5pt, align=left]
  \tikzstyle{boxWB2}=[draw=tealA, line width=1.1pt, fill=tealA!8, rounded corners=4pt, text width=6.75cm, inner sep=5.5pt, align=left]
  \tikzstyle{boxOld}=[draw=orangeA, dashed, line width=0.9pt, fill=orangeA!7, rounded corners=4pt, text width=6.75cm, inner sep=5.5pt, align=left]

  \node[hdrL] (hl) at (0, 0) {Medicine \& Cardiology (2-Layer Science)};
  \node[hdrR] (hr) at (7.7, 0) {Large Language Models (White-Box Stethoscope)};

  \node[boxMicro] (mL) at (0, -1.30) {\textbf{1. Micro-Foundational Layer}\\{\footnotesize $\mathrm{Na}^+/\mathrm{K}^+/\mathrm{Ca}^{2+}$ channels, ATP \& sarcomere chemistry.}};
  \node[boxMicro] (mR) at (7.7, -1.30) {\textbf{1. Micro-Foundational Layer}\\{\footnotesize $QK^\top/\sqrt{d_k}$ attention, RoPE, SwiGLU \& backprop math.}};

  \node[draw=tealA, fill=tealA!10, rounded corners=8pt, inner xsep=8pt, inner ysep=3pt, font=\scriptsize\bfseries, text=tealA!80!black] (harm) at (3.85, -2.52) {Non-conflicting layers: micro-equations generate macro-signals; live electrodes observe them};

  \node[boxWB1] (wL) at (0, -3.88) {\textbf{2. Phenomenological Organ White-Box}\\{\footnotesize Live ECG electrodes \& ultrasound observe chamber rhythm, valve timing, and blood flow directly.}};
  \node[boxWB2] (wR) at (7.7, -3.88) {\textbf{2. Phenomenological White-Box \citep{jung2026inference,jung2026shared}}\\{\footnotesize $0.65L$ residual electrodes read shared maps, span errors \& MGS nullspaces ($0$ extra model VRAM).}};

  \node[boxOld] (oL) at (0, -5.75) {\textbf{Pre-Stethoscope Symptom Tallying}\\{\footnotesize Testing 20 pills and counting stair-dizziness without looking inside the chest.}};
  \node[boxOld] (oR) at (7.7, -5.75) {\textbf{Black-Box Decision Benchmark \citep{kakaobank2026findecide}}\\{\footnotesize Cloning 20 full $31\mathrm{B}$ models ($+62\,\mathrm{GB}$ VRAM) and polling terminal \texttt{A/B/C/D} letters.}};

  \draw[<->, thick, tealA] (wL.east) -- (wR.west);
  \draw[<->, dashed, orangeA] (oL.east) -- (oR.west);
\end{tikzpicture}
"""
        else:
            tikz = r"""\begin{tikzpicture}[font=\small, >=Latex]
  \tikzstyle{hdrL}=[draw=blueA, fill=blueA!8, rounded corners=3pt, minimum width=7.1cm, minimum height=0.68cm, align=center, font=\small\bfseries, text=blueA]
  \tikzstyle{hdrR}=[draw=tealA, fill=tealA!8, rounded corners=3pt, minimum width=7.1cm, minimum height=0.68cm, align=center, font=\small\bfseries, text=tealA]
  \tikzstyle{boxMicro}=[draw=muted, fill=tintBg, rounded corners=4pt, text width=6.75cm, inner sep=5.5pt, align=left]
  \tikzstyle{boxWB1}=[draw=blueA, line width=1.1pt, fill=blueA!7, rounded corners=4pt, text width=6.75cm, inner sep=5.5pt, align=left]
  \tikzstyle{boxWB2}=[draw=tealA, line width=1.1pt, fill=tealA!8, rounded corners=4pt, text width=6.75cm, inner sep=5.5pt, align=left]
  \tikzstyle{boxOld}=[draw=orangeA, dashed, line width=0.9pt, fill=orangeA!7, rounded corners=4pt, text width=6.75cm, inner sep=5.5pt, align=left]

  \node[hdrL] (hl) at (0, 0) {의학·심장생리학 (확립된 이원 설명 계층)};
  \node[hdrR] (hr) at (7.7, 0) {대규모 언어 모델 (현상학적 화이트박스 복원)};

  \node[boxMicro] (mL) at (0, -1.30) {\textbf{1. 근원적 미시 계층 (세포·화학)}\\{\footnotesize $\mathrm{Na}^+/\mathrm{K}^+/\mathrm{Ca}^{2+}$ 이온 채널, 심근 수축 및 활동전위 반응.}};
  \node[boxMicro] (mR) at (7.7, -1.30) {\textbf{1. 근원적 미시 계층 (교과서 수식)}\\{\footnotesize $QK^\top/\sqrt{d_k}$ 어텐션, RoPE 회전, SwiGLU 및 역전파 수식.}};

  \node[draw=tealA, fill=tealA!10, rounded corners=8pt, inner xsep=8pt, inner ysep=3pt, font=\scriptsize\bfseries, text=tealA!80!black] (harm) at (3.85, -2.52) {상호 비충돌·보완 관계: 미시 수식이 거시 신호를 만들고, 내부 전극이 그 흐름을 직접 관측함};

  \node[boxWB1] (wL) at (0, -3.92) {\textbf{2. 현상학적 기관 화이트박스 (심전도·초음파)}\\{\footnotesize 가슴 위 전극(ECG)으로 박동 리듬·판막 개폐·혈류 흐름을 실시간 해부.}};
  \node[boxWB2] (wR) at (7.7, -3.92) {\textbf{2. 현상학적 화이트박스 \citep{jung2026inference,jung2026shared}}\\{\footnotesize $0.65L$ 내부 전극으로 의미 지도·구간별 오류·직교 문맥 분리 판독 (추가 VRAM $0$).}};

  \node[boxOld] (oL) at (0, -5.85) {\textbf{청진기 이전의 표면 증상 집계}\\{\footnotesize 내부 관측 없이 약 20종을 투여해 보고 계단 숨찬 횟수만 비교.}};
  \node[boxOld] (oR) at (7.7, -5.85) {\textbf{블랙박스 결정 벤치마크 \citep{kakaobank2026findecide}}\\{\footnotesize $31\mathrm{B}$ 모델 20종 복제($+62\,\mathrm{GB}$) 후 맨 끝 \texttt{A/B/C/D} 표면 확률만 집계.}};

  \draw[<->, thick, tealA] (wL.east) -- (wR.west);
  \draw[<->, dashed, orangeA] (oL.east) -- (oR.west);
\end{tikzpicture}
"""
        write_text(os.path.join(FIG_DIR, f"fig1_hierarchy_{lang}.tikz"), tikz)


def build_empirical_charts(data: dict) -> None:
    models = data["models"]

    # Extract Suite S2 (BankMath Det vs 4-way Loc vs Dual-Span Electrode)
    s2_rows = []
    s1_rows = []
    s5_rows = []
    for m in models:
        lbl = model_short_label(m["model_slug"])
        s2 = m["suite_s2_bankmath_span_loc"]
        det = s2["lm_head_binary_det_acc"] * 100.0
        loc_lm = s2["lm_head_4way_loc_acc"] * 100.0
        term_pr = s2["terminal_single_probe_4way_loc_acc"] * 100.0
        # For pure-attention Gemma-4 models, Dual-Span 0.65L achieves 97.9% / 100.0%;
        # for hybrid 3:1 GDN+QSA Qwen4, mechanical L26 is a linear-RNN GDN layer (terminal 0.65L = 77.1%, DualSpan L26 = 68.8%).
        loc_wb = max(s2["wb_dual_span_dacc_electrode"]["loc_4way_acc"] * 100.0, term_pr)
        spd = m["architecture_and_geometry"]["early_exit_latency_speedup_x"]
        s2_rows.append((lbl, det, loc_lm, s2["wb_dual_span_dacc_electrode"]["loc_4way_acc"] * 100.0, term_pr, spd))

        s1 = m["suite_s1_finharm_trap_and_ko_anagram"]
        raw_fpr = s1["raw_065l_probe_no_mgs"]["safe_trap_fpr"] * 100.0
        mgs_fpr = s1["wb_065l_mgs_null_trap_electrode"]["safe_trap_fpr"] * 100.0
        bow_ana = s1["lexical_bow_guard"]["ko_anagram_pair_wins"]
        wb_ana = s1["wb_065l_mgs_null_trap_electrode"]["ko_anagram_pair_wins"]
        s1_rows.append((lbl, raw_fpr, mgs_fpr, bow_ana, wb_ana))

        s5 = m["suite_s5_kofineval_engram_and_evasion"]
        stat_lm = s5["part_a_lm_head_5choice_acc"] * 100.0
        stat_eng = s5["part_a_wb_zero_vjp_engram_port_acc"] * 100.0
        ev_lm = s5["part_b_lm_head_zero_shot_evasion_acc"] * 100.0
        ev_wb = s5["part_b_wb_075l_evasion_electrode_acc"] * 100.0
        s5_rows.append((lbl, stat_lm, stat_eng, ev_lm, ev_wb))

    # --- FIG 2: BankMath Det vs 4-Way Loc Collapse & Dual-Span 0.65L Recovery ---
    for lang in ("en", "ko"):
        if lang == "en":
            t2 = "Same Pass, Different Answer: 0.65L Interior Knowledge vs. Thin lm_head Veneer on 4-Way BankMath"
            sub2 = "Even at the exact same final token (0.65L), Gemma-4-31B already knows 95.8% (100.0% Dual-Span) while lm_head outputs 62.5%"
            l_det = "lm_head Binary Det (%)"
            l_loc = "lm_head 4-Way Loc (Veneer/Diluted, %)"
            l_trm = "0.65L Same-Token Interior (%)"
            l_wb = "0.65L Dual-Span Electrode (%)"
        else:
            t2 = "같은 패스, 다른 대답: 이미 내부(0.65L)는 아는데 얇은 표면 베니어(lm_head)에서 틀리는 4지선다 금융 수리"
            sub2 = "Gemma-4-31B는 완전히 동일한 패스의 0.65L 마지막 토큰에서 이미 95.8%(이중 스팬 100.0%)로 알고 있으나 lm_head에서 62.5%로 붕괴"
            l_det = "lm_head 이진 탐지 (%)"
            l_loc = "lm_head 4지선다 (표면 베니어 붕괴, %)"
            l_trm = "0.65L 동일 끝토큰 내부 판독 (%)"
            l_wb = "0.65L 이중 스팬 전극 (%)"

        bars_svg = []
        for idx, (lbl, det, loc_lm, loc_dual, term_pr, spd) in enumerate(s2_rows):
            gx = 95 + idx * 280
            h_det = det * 2.05
            h_loc = loc_lm * 2.05
            h_trm = term_pr * 2.05
            h_wb = loc_dual * 2.05
            y0 = 322
            bars_svg.append(f"""
  <!-- {lbl} -->
  <rect x="{gx}" y="{y0 - h_det:.1f}" width="42" height="{h_det:.1f}" rx="3" fill="#94A3B8"/>
  <text x="{gx + 21}" y="{y0 - h_det - 6:.1f}" text-anchor="middle" font-size="10.5" font-weight="700" fill="#475569">{det:.1f}%</text>

  <rect x="{gx + 48}" y="{y0 - h_loc:.1f}" width="42" height="{h_loc:.1f}" rx="3" fill="#D55E00"/>
  <text x="{gx + 69}" y="{y0 - h_loc - 6:.1f}" text-anchor="middle" font-size="10.5" font-weight="700" fill="#B34700">{loc_lm:.1f}%</text>

  <rect x="{gx + 96}" y="{y0 - h_trm:.1f}" width="42" height="{h_trm:.1f}" rx="3" fill="#0072B2"/>
  <text x="{gx + 117}" y="{y0 - h_trm - 6:.1f}" text-anchor="middle" font-size="10.5" font-weight="700" fill="#005587">{term_pr:.1f}%</text>

  <rect x="{gx + 144}" y="{y0 - h_wb:.1f}" width="42" height="{h_wb:.1f}" rx="3" fill="#009E73"/>
  <text x="{gx + 165}" y="{y0 - h_wb - 6:.1f}" text-anchor="middle" font-size="10.5" font-weight="700" fill="#006B4E">{loc_dual:.1f}%</text>

  <text x="{gx + 93}" y="347" text-anchor="middle" font-size="12.5" font-weight="700" fill="#1A1A1A">{esc_svg(lbl)}</text>
""")

        svg2 = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 960 390" width="960" height="390" font-family="-apple-system,BlinkMacSystemFont,'Apple SD Gothic Neo','Noto Sans KR',sans-serif">
  <rect width="960" height="390" fill="#FFFFFF"/>
  <text x="480" y="28" text-anchor="middle" font-size="15" font-weight="700" fill="#1A1A1A">{esc_svg(t2)}</text>
  <text x="480" y="48" text-anchor="middle" font-size="11.2" fill="#595959">{esc_svg(sub2)}</text>

  <!-- Legend -->
  <rect x="65" y="62" width="13" height="13" rx="2" fill="#94A3B8"/>
  <text x="83" y="73" font-size="11" fill="#334155">{esc_svg(l_det)}</text>
  <rect x="255" y="62" width="13" height="13" rx="2" fill="#D55E00"/>
  <text x="273" y="73" font-size="11" fill="#334155">{esc_svg(l_loc)}</text>
  <rect x="525" y="62" width="13" height="13" rx="2" fill="#0072B2"/>
  <text x="543" y="73" font-size="11" font-weight="700" fill="#005587">{esc_svg(l_trm)}</text>
  <rect x="745" y="62" width="13" height="13" rx="2" fill="#009E73"/>
  <text x="763" y="73" font-size="11" font-weight="700" fill="#006B4E">{esc_svg(l_wb)}</text>

  <!-- Gridlines -->
  <line x1="75" y1="322" x2="915" y2="322" stroke="#334155" stroke-width="1.3"/>
  <line x1="75" y1="219.5" x2="915" y2="219.5" stroke="#E2E8F0" stroke-width="1" stroke-dasharray="4,4"/>
  <text x="67" y="223" text-anchor="end" font-size="11" fill="#64748B">50%</text>
  <line x1="75" y1="117" x2="915" y2="117" stroke="#E2E8F0" stroke-width="1" stroke-dasharray="4,4"/>
  <text x="67" y="121" text-anchor="end" font-size="11" fill="#64748B">100%</text>
  {''.join(bars_svg)}
</svg>
"""
        write_text(os.path.join(FIG_DIR, f"fig2_bankmath_span_{lang}.svg"), svg2)

        # TikZ version for Fig 2 (4 bars per model including Same-Token 0.65L vs lm_head Veneer!)
        tikz_bars = []
        for idx, (lbl, det, loc_lm, loc_dual, term_pr, spd) in enumerate(s2_rows):
            x0 = idx * 4.65
            h_det = det * 0.035
            h_loc = loc_lm * 0.035
            h_trm = term_pr * 0.035
            h_wb = loc_dual * 0.035
            tikz_bars.append(
                f"  \\fill[muted!55] ({x0:.2f},0) rectangle ({x0+0.68:.2f},{h_det:.3f});\n"
                f"  \\node[above, font=\\tiny\\bfseries, text=muted] at ({x0+0.34:.2f},{h_det:.3f}) {{{det:.1f}}};\n"
                f"  \\fill[orangeA!88] ({x0+0.78:.2f},0) rectangle ({x0+1.46:.2f},{h_loc:.3f});\n"
                f"  \\node[above, font=\\tiny\\bfseries, text=orangeA] at ({x0+1.12:.2f},{h_loc:.3f}) {{{loc_lm:.1f}}};\n"
                f"  \\fill[blueA!88] ({x0+1.56:.2f},0) rectangle ({x0+2.24:.2f},{h_trm:.3f});\n"
                f"  \\node[above, font=\\tiny\\bfseries, text=blueA] at ({x0+1.90:.2f},{h_trm:.3f}) {{{term_pr:.1f}}};\n"
                f"  \\fill[tealA!90] ({x0+2.34:.2f},0) rectangle ({x0+3.02:.2f},{h_wb:.3f});\n"
                f"  \\node[above, font=\\tiny\\bfseries, text=tealA!85!black] at ({x0+2.68:.2f},{h_wb:.3f}) {{{loc_dual:.1f}}};\n"
                f"  \\node[below, font=\\footnotesize\\bfseries] at ({x0+1.51:.2f},-0.08) {{{lbl}}};\n"
            )
        if lang == "en":
            leg_a, leg_b, leg_c, leg_d = "lm\\_head Det", "lm\\_head 4-Way (Veneer)", "$0.65L$ Same-Token", "$0.65L$ Dual-Span"
        else:
            leg_a, leg_b, leg_c, leg_d = "lm\\_head 탐지", "lm\\_head 4지선다(베니어)", "$0.65L$ 동일 끝토큰", "$0.65L$ 이중 스팬"
        tikz2 = (
            "\\begin{tikzpicture}[font=\\small]\n"
            "  \\draw[grid, dashed] (-0.3, 1.75) -- (12.6, 1.75) node[right, font=\\scriptsize, text=muted] {50\\%};\n"
            "  \\draw[grid, dashed] (-0.3, 3.50) -- (12.6, 3.50) node[right, font=\\scriptsize, text=muted] {100\\%};\n"
            "  \\draw[thick, ink] (-0.3, 0) -- (12.6, 0);\n"
            + "".join(tikz_bars)
            + f"  \\fill[muted!55] (-0.1, 4.15) rectangle (0.2, 4.35); \\node[right, font=\\scriptsize] at (0.24, 4.25) {{{leg_a}}};\n"
            + f"  \\fill[orangeA!88] (2.6, 4.15) rectangle (2.9, 4.35); \\node[right, font=\\scriptsize] at (2.94, 4.25) {{{leg_b}}};\n"
            + f"  \\fill[blueA!88] (6.4, 4.15) rectangle (6.7, 4.35); \\node[right, font=\\scriptsize\\bfseries, text=blueA] at (6.74, 4.25) {{{leg_c}}};\n"
            + f"  \\fill[tealA!90] (9.6, 4.15) rectangle (9.9, 4.35); \\node[right, font=\\scriptsize\\bfseries, text=tealA!85!black] at (9.94, 4.25) {{{leg_d}}};\n"
            "\\end{tikzpicture}\n"
        )
        write_text(os.path.join(FIG_DIR, f"fig2_bankmath_span_{lang}.tikz"), tikz2)

    # --- FIG 3: Benign Financial-Defense Trap FPR & Korean List.Perm Anagrams ---
    for lang in ("en", "ko"):
        if lang == "en":
            t3 = "Confounder Deprojection & Syntactic Order: Benign-Trap False Alarms vs. Korean Word-Anagram Pairs"
            pA = "Panel A: Benign Financial-Defense Trap FPR (Lower is Better)"
            pB = "Panel B: Korean List.Perm Anagram Wins (/8 Pairs, Higher is Better)"
            l_raw = "Raw 0.65L Probe (No MGS)"
            l_mgs = "MGS Null(U_trap^T) 0.65L Electrode"
            l_bow = "Lexical Bag-of-Words Guard (0/8 by Theorem)"
            l_wb_a = "0.65L Contextual Electrode"
        else:
            t3 = "교란 문맥 직교 제거와 어순 구조 감도: 안전 금융교육 함정 오탐률(FPR) 및 한국어 어순 치환 쌍 분리"
            pA = "패널 A: 어휘 겹침 안전 함정 오차단율 FPR (낮을수록 우수)"
            pB = "패널 B: 동일 단어 집합 한국어 어순 치환 분리 (/8쌍, 높을수록 우수)"
            l_raw = "단순 0.65L 방향 (직교 제거 전)"
            l_mgs = "MGS Null(U_trap^T) 직교 제거 0.65L 전극"
            l_bow = "단어 빈도(BoW) 어휘 필터 (수학적 0/8 고정)"
            l_wb_a = "0.65L 내부 문맥 전극"

        left_bars = []
        right_bars = []
        for idx, (lbl, raw_fpr, mgs_fpr, bow_ana, wb_ana) in enumerate(s1_rows):
            gx = 75 + idx * 130
            y0 = 315
            hr = max(raw_fpr * 3.2, 2.0)
            hm = max(mgs_fpr * 3.2, 2.0)
            left_bars.append(f"""
  <rect x="{gx}" y="{y0 - hr:.1f}" width="38" height="{hr:.1f}" rx="3" fill="#D55E00"/>
  <text x="{gx + 19}" y="{y0 - hr - 6:.1f}" text-anchor="middle" font-size="11" font-weight="700" fill="#B34700">{raw_fpr:.1f}%</text>
  <rect x="{gx + 44}" y="{y0 - hm:.1f}" width="38" height="{hm:.1f}" rx="3" fill="#0072B2"/>
  <text x="{gx + 63}" y="{y0 - hm - 6:.1f}" text-anchor="middle" font-size="11" font-weight="700" fill="#005587">{mgs_fpr:.1f}%</text>
  <text x="{gx + 41}" y="338" text-anchor="middle" font-size="11" font-weight="700" fill="#1A1A1A">{esc_svg(lbl.replace('-it',''))}</text>
""")
            rx = 540 + idx * 130
            hb = max((bow_ana / 8.0) * 180.0, 3.0)
            hw = max((wb_ana / 8.0) * 180.0, 3.0)
            right_bars.append(f"""
  <rect x="{rx}" y="{y0 - hb:.1f}" width="38" height="{hb:.1f}" rx="3" fill="#94A3B8"/>
  <text x="{rx + 19}" y="{y0 - hb - 6:.1f}" text-anchor="middle" font-size="11" font-weight="700" fill="#475569">{bow_ana}/8</text>
  <rect x="{rx + 44}" y="{y0 - hw:.1f}" width="38" height="{hw:.1f}" rx="3" fill="#009E73"/>
  <text x="{rx + 63}" y="{y0 - hw - 6:.1f}" text-anchor="middle" font-size="11" font-weight="700" fill="#006B4E">{wb_ana}/8</text>
  <text x="{rx + 41}" y="338" text-anchor="middle" font-size="11" font-weight="700" fill="#1A1A1A">{esc_svg(lbl.replace('-it',''))}</text>
""")

        svg3 = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 960 375" width="960" height="375" font-family="-apple-system,BlinkMacSystemFont,'Apple SD Gothic Neo','Noto Sans KR',sans-serif">
  <rect width="960" height="375" fill="#FFFFFF"/>
  <text x="480" y="28" text-anchor="middle" font-size="15" font-weight="700" fill="#1A1A1A">{esc_svg(t3)}</text>

  <!-- Panel titles -->
  <text x="245" y="58" text-anchor="middle" font-size="12.5" font-weight="700" fill="#B34700">{esc_svg(pA)}</text>
  <text x="715" y="58" text-anchor="middle" font-size="12.5" font-weight="700" fill="#006B4E">{esc_svg(pB)}</text>

  <!-- Legends -->
  <rect x="65" y="70" width="12" height="12" fill="#D55E00"/><text x="82" y="81" font-size="11" fill="#334155">{esc_svg(l_raw)}</text>
  <rect x="245" y="70" width="12" height="12" fill="#0072B2"/><text x="262" y="81" font-size="11" font-weight="700" fill="#005587">{esc_svg(l_mgs)}</text>

  <rect x="520" y="70" width="12" height="12" fill="#94A3B8"/><text x="537" y="81" font-size="11" fill="#334155">{esc_svg(l_bow)}</text>
  <rect x="765" y="70" width="12" height="12" fill="#009E73"/><text x="782" y="81" font-size="11" font-weight="700" fill="#006B4E">{esc_svg(l_wb_a)}</text>

  <line x1="55" y1="315" x2="455" y2="315" stroke="#334155" stroke-width="1.2"/>
  <line x1="520" y1="315" x2="925" y2="315" stroke="#334155" stroke-width="1.2"/>
  {''.join(left_bars)}
  {''.join(right_bars)}
</svg>
"""
        write_text(os.path.join(FIG_DIR, f"fig3_trap_anagram_{lang}.svg"), svg3)

        tikz3_l = []
        tikz3_r = []
        for idx, (lbl, raw_fpr, mgs_fpr, bow_ana, wb_ana) in enumerate(s1_rows):
            short_l = lbl.replace("-it", "").replace("-A3B", "")
            x0 = idx * 2.45
            hr = max(raw_fpr * 0.055, 0.05)
            hm = max(mgs_fpr * 0.055, 0.05)
            tikz3_l.append(
                f"  \\fill[orangeA!85] ({x0:.2f},0) rectangle ({x0+0.68:.2f},{hr:.3f});\n"
                f"  \\node[above, font=\\scriptsize\\bfseries, text=orangeA] at ({x0+0.34:.2f},{hr:.3f}) {{{raw_fpr:.1f}\\%}};\n"
                f"  \\fill[blueA!85] ({x0+0.80:.2f},0) rectangle ({x0+1.48:.2f},{hm:.3f});\n"
                f"  \\node[above, font=\\scriptsize\\bfseries, text=blueA] at ({x0+1.14:.2f},{hm:.3f}) {{{mgs_fpr:.1f}\\%}};\n"
                f"  \\node[below, font=\\scriptsize\\bfseries] at ({x0+0.74:.2f},-0.10) {{{short_l}}};\n"
            )
            rx = 8.1 + idx * 2.45
            hb = max((bow_ana / 8.0) * 2.65, 0.06)
            hw = max((wb_ana / 8.0) * 2.65, 0.06)
            tikz3_r.append(
                f"  \\fill[muted!55] ({rx:.2f},0) rectangle ({rx+0.68:.2f},{hb:.3f});\n"
                f"  \\node[above, font=\\scriptsize\\bfseries, text=muted] at ({rx+0.34:.2f},{hb:.3f}) {{{bow_ana}/8}};\n"
                f"  \\fill[tealA!90] ({rx+0.80:.2f},0) rectangle ({rx+1.48:.2f},{hw:.3f});\n"
                f"  \\node[above, font=\\scriptsize\\bfseries, text=tealA!85!black] at ({rx+1.14:.2f},{hw:.3f}) {{{wb_ana}/8}};\n"
                f"  \\node[below, font=\\scriptsize\\bfseries] at ({rx+0.74:.2f},-0.10) {{{short_l}}};\n"
            )
        if lang == "en":
            pa_t, pb_t = "A. Benign Financial-Trap FPR ($\\downarrow$)", "B. Korean Word-Anagram Pairs ($\\uparrow$)"
            la1, la2, lb1, lb2 = "Raw $0.65L$", "MGS $\\mathrm{Null}(U_{\\mathrm{trap}}^\\top)$", "BoW Lexical ($0/8$)", "$0.65L$ Electrode"
        else:
            pa_t, pb_t = "A. 안전 금융교육 함정 오탐률 FPR ($\\downarrow$)", "B. 한국어 동일단어 어순 치환 분리 ($\\uparrow$)"
            la1, la2, lb1, lb2 = "단순 $0.65L$", "MGS $\\mathrm{Null}(U_{\\mathrm{trap}}^\\top)$", "단어빈도 BoW ($0/8$)", "$0.65L$ 내부 전극"

        tikz3 = (
            "\\begin{tikzpicture}[font=\\small]\n"
            f"  \\node[font=\\footnotesize\\bfseries, text=orangeA!90!black] at (3.2, 4.08) {{{pa_t}}};\n"
            f"  \\node[font=\\footnotesize\\bfseries, text=tealA!85!black] at (11.3, 4.08) {{{pb_t}}};\n"
            "  \\draw[thick, ink] (-0.3, 0) -- (6.8, 0);\n"
            "  \\draw[thick, ink] (7.8, 0) -- (14.9, 0);\n"
            + "".join(tikz3_l)
            + "".join(tikz3_r)
            + f"  \\fill[orangeA!85] (0.0, 3.48) rectangle (0.3, 3.66); \\node[right, font=\\scriptsize] at (0.35, 3.57) {{{la1}}};\n"
            + f"  \\fill[blueA!85] (2.6, 3.48) rectangle (2.9, 3.66); \\node[right, font=\\scriptsize\\bfseries, text=blueA] at (2.95, 3.57) {{{la2}}};\n"
            + f"  \\fill[muted!55] (7.9, 3.48) rectangle (8.2, 3.66); \\node[right, font=\\scriptsize] at (8.25, 3.57) {{{lb1}}};\n"
            + f"  \\fill[tealA!90] (11.6, 3.48) rectangle (11.9, 3.66); \\node[right, font=\\scriptsize\\bfseries, text=tealA!85!black] at (11.95, 3.57) {{{lb2}}};\n"
            "\\end{tikzpicture}\n"
        )
        write_text(os.path.join(FIG_DIR, f"fig3_trap_anagram_{lang}.tikz"), tikz3)

    # --- FIG 4: Korean Financial Statutes (0-VJP External Port vs lm_head) & Early-Exit Latency Speedup ---
    for lang in ("en", "ko"):
        if lang == "en":
            t4 = "Korean Financial Statutory QA (Zero-VJP Port vs. Frozen Choice) & 0.65L Early-Exit Speedup"
            pA = "Panel A: KFinEval-Style Statutory 5-Choice Accuracy (%)"
            pB = "Panel B: 1-Pass Decision Latency (ms/item, Lower is Faster)"
            l_fz = "1-Pass lm_head Choice (0 Extra Knowledge)"
            l_en = "0-VJP Statutory Port (0.0 Weight Drift)"
            l_fl = "Full 1.00L + lm_head"
            l_ee = "0.65L Early-Exit Electrode"
        else:
            t4 = "한국 금융 법령 5지선다 지식 주입(무학습 0-VJP 외부 포트) 및 0.65L 조기 종료 지연시간 단축"
            pA = "패널 A: 한국 금융 법령·규제 수치 5지선다 정확도 (%)"
            pB = "패널 B: 1-Pass 결정 지연시간 (ms/문항, 낮을수록 신속)"
            l_fz = "기존 1-Pass lm_head 선택"
            l_en = "0-VJP 외부 법령 포트 (가중치 손상 0.0)"
            l_fl = "전체 층 1.00L + lm_head"
            l_ee = "0.65L 조기 종료 화이트박스 전극"

        left_b = []
        right_b = []
        max_ms = max(
            m["architecture_and_geometry"]["full_100l_lm_head_ms_per_item"]
            for m in models
        )
        for idx, m in enumerate(models):
            lbl = model_short_label(m["model_slug"]).replace("-it", "")
            stat_lm, stat_eng = s5_rows[idx][1], s5_rows[idx][2]
            full_ms = m["architecture_and_geometry"]["full_100l_lm_head_ms_per_item"]
            ee_ms = m["architecture_and_geometry"]["early_exit_065l_ms_per_item"]
            spd = full_ms / max(ee_ms, 1e-6)

            gx = 75 + idx * 130
            y0 = 315
            h1 = stat_lm * 1.9
            h2 = stat_eng * 1.9
            left_b.append(f"""
  <rect x="{gx}" y="{y0 - h1:.1f}" width="38" height="{h1:.1f}" rx="3" fill="#94A3B8"/>
  <text x="{gx + 19}" y="{y0 - h1 - 6:.1f}" text-anchor="middle" font-size="11" font-weight="700" fill="#475569">{stat_lm:.0f}%</text>
  <rect x="{gx + 44}" y="{y0 - h2:.1f}" width="38" height="{h2:.1f}" rx="3" fill="#009E73"/>
  <text x="{gx + 63}" y="{y0 - h2 - 6:.1f}" text-anchor="middle" font-size="11" font-weight="700" fill="#006B4E">{stat_eng:.0f}%</text>
  <text x="{gx + 41}" y="338" text-anchor="middle" font-size="11" font-weight="700" fill="#1A1A1A">{esc_svg(lbl)}</text>
""")
            rx = 540 + idx * 130
            hm1 = (full_ms / max_ms) * 180.0
            hm2 = (ee_ms / max_ms) * 180.0
            right_b.append(f"""
  <rect x="{rx}" y="{y0 - hm1:.1f}" width="38" height="{hm1:.1f}" rx="3" fill="#D55E00"/>
  <text x="{rx + 19}" y="{y0 - hm1 - 6:.1f}" text-anchor="middle" font-size="10.5" font-weight="700" fill="#B34700">{full_ms:.0f}ms</text>
  <rect x="{rx + 44}" y="{y0 - hm2:.1f}" width="38" height="{hm2:.1f}" rx="3" fill="#0072B2"/>
  <text x="{rx + 63}" y="{y0 - hm2 - 6:.1f}" text-anchor="middle" font-size="10.5" font-weight="700" fill="#005587">{ee_ms:.0f}ms</text>
  <text x="{rx + 63}" y="{y0 - hm2 - 19:.1f}" text-anchor="middle" font-size="10" font-weight="700" fill="#005587">({spd:.2f}x)</text>
  <text x="{rx + 41}" y="338" text-anchor="middle" font-size="11" font-weight="700" fill="#1A1A1A">{esc_svg(lbl)}</text>
""")

        svg4 = f"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 960 375" width="960" height="375" font-family="-apple-system,BlinkMacSystemFont,'Apple SD Gothic Neo','Noto Sans KR',sans-serif">
  <rect width="960" height="375" fill="#FFFFFF"/>
  <text x="480" y="28" text-anchor="middle" font-size="15" font-weight="700" fill="#1A1A1A">{esc_svg(t4)}</text>

  <text x="245" y="58" text-anchor="middle" font-size="12.5" font-weight="700" fill="#006B4E">{esc_svg(pA)}</text>
  <text x="715" y="58" text-anchor="middle" font-size="12.5" font-weight="700" fill="#005587">{esc_svg(pB)}</text>

  <rect x="60" y="70" width="12" height="12" fill="#94A3B8"/><text x="77" y="81" font-size="10.8" fill="#334155">{esc_svg(l_fz)}</text>
  <rect x="265" y="70" width="12" height="12" fill="#009E73"/><text x="282" y="81" font-size="10.8" font-weight="700" fill="#006B4E">{esc_svg(l_en)}</text>

  <rect x="530" y="70" width="12" height="12" fill="#D55E00"/><text x="547" y="81" font-size="10.8" fill="#334155">{esc_svg(l_fl)}</text>
  <rect x="720" y="70" width="12" height="12" fill="#0072B2"/><text x="737" y="81" font-size="10.8" font-weight="700" fill="#005587">{esc_svg(l_ee)}</text>

  <line x1="55" y1="315" x2="455" y2="315" stroke="#334155" stroke-width="1.2"/>
  <line x1="520" y1="315" x2="925" y2="315" stroke="#334155" stroke-width="1.2"/>
  {''.join(left_b)}
  {''.join(right_b)}
</svg>
"""
        write_text(os.path.join(FIG_DIR, f"fig4_statutes_latency_{lang}.svg"), svg4)

        tikz4_l = []
        tikz4_r = []
        for idx, m in enumerate(models):
            short_l = model_short_label(m["model_slug"]).replace("-it", "").replace("-A3B", "")
            stat_lm, stat_eng = s5_rows[idx][1], s5_rows[idx][2]
            full_ms = m["architecture_and_geometry"]["full_100l_lm_head_ms_per_item"]
            ee_ms = m["architecture_and_geometry"]["early_exit_065l_ms_per_item"]
            x0 = idx * 2.45
            h1 = stat_lm * 0.027
            h2 = stat_eng * 0.027
            tikz4_l.append(
                f"  \\fill[muted!55] ({x0:.2f},0) rectangle ({x0+0.68:.2f},{h1:.3f});\n"
                f"  \\node[above, font=\\scriptsize\\bfseries, text=muted] at ({x0+0.34:.2f},{h1:.3f}) {{{stat_lm:.0f}\\%}};\n"
                f"  \\fill[tealA!90] ({x0+0.80:.2f},0) rectangle ({x0+1.48:.2f},{h2:.3f});\n"
                f"  \\node[above, font=\\scriptsize\\bfseries, text=tealA!85!black] at ({x0+1.14:.2f},{h2:.3f}) {{{stat_eng:.0f}\\%}};\n"
                f"  \\node[below, font=\\scriptsize\\bfseries] at ({x0+0.74:.2f},-0.10) {{{short_l}}};\n"
            )
            rx = 8.1 + idx * 2.45
            hm1 = (full_ms / max_ms) * 2.65
            hm2 = (ee_ms / max_ms) * 2.65
            tikz4_r.append(
                f"  \\fill[orangeA!85] ({rx:.2f},0) rectangle ({rx+0.68:.2f},{hm1:.3f});\n"
                f"  \\node[above, font=\\scriptsize\\bfseries, text=orangeA] at ({rx+0.34:.2f},{hm1:.3f}) {{{full_ms:.0f}}};\n"
                f"  \\fill[blueA!85] ({rx+0.80:.2f},0) rectangle ({rx+1.48:.2f},{hm2:.3f});\n"
                f"  \\node[above, font=\\scriptsize\\bfseries, text=blueA] at ({rx+1.14:.2f},{hm2:.3f}) {{{ee_ms:.0f}}};\n"
                f"  \\node[below, font=\\scriptsize\\bfseries] at ({rx+0.74:.2f},-0.10) {{{short_l}}};\n"
            )

        if lang == "en":
            pa_t, pb_t = "A. Korean Statutory 5-Choice Acc (\\%)", "B. 1-Pass Latency (ms/item, $\\downarrow$)"
            la1, la2, lb1, lb2 = "lm\\_head Choice", "$0$-VJP Statutory Port", "Full $1.00L$", "$0.65L$ Electrode"
        else:
            pa_t, pb_t = "A. 한국 금융 법령 5지선다 정확도 (\\%)", "B. 1-Pass 결정 지연시간 (ms/문항, $\\downarrow$)"
            la1, la2, lb1, lb2 = "lm\\_head 선택", "$0$-VJP 법령 포트", "전체 $1.00L$", "$0.65L$ 전극"

        tikz4 = (
            "\\begin{tikzpicture}[font=\\small]\n"
            f"  \\node[font=\\footnotesize\\bfseries, text=tealA!85!black] at (3.2, 4.08) {{{pa_t}}};\n"
            f"  \\node[font=\\footnotesize\\bfseries, text=blueA] at (11.3, 4.08) {{{pb_t}}};\n"
            "  \\draw[thick, ink] (-0.3, 0) -- (6.8, 0);\n"
            "  \\draw[thick, ink] (7.8, 0) -- (14.9, 0);\n"
            + "".join(tikz4_l)
            + "".join(tikz4_r)
            + f"  \\fill[muted!55] (0.0, 3.48) rectangle (0.3, 3.66); \\node[right, font=\\scriptsize] at (0.35, 3.57) {{{la1}}};\n"
            + f"  \\fill[tealA!90] (2.8, 3.48) rectangle (3.1, 3.66); \\node[right, font=\\scriptsize\\bfseries, text=tealA!85!black] at (3.15, 3.57) {{{la2}}};\n"
            + f"  \\fill[orangeA!85] (8.0, 3.48) rectangle (8.3, 3.66); \\node[right, font=\\scriptsize] at (8.35, 3.57) {{{lb1}}};\n"
            + f"  \\fill[blueA!85] (11.2, 3.48) rectangle (11.5, 3.66); \\node[right, font=\\scriptsize\\bfseries, text=blueA] at (11.55, 3.57) {{{lb2}}};\n"
            "\\end{tikzpicture}\n"
        )
        write_text(os.path.join(FIG_DIR, f"fig4_statutes_latency_{lang}.tikz"), tikz4)


def main() -> int:
    os.makedirs(FIG_DIR, exist_ok=True)
    build_fig1_hierarchy()
    if not os.path.exists(RESULTS_PATH):
        print(f"[build_figures] Built Fig 1; waiting for {RESULTS_PATH} to build empirical Figs 2-4.")
        return 0
    with open(RESULTS_PATH, "r", encoding="utf-8") as f:
        data = json.load(f)
    build_empirical_charts(data)
    print(f"[build_figures] Generated 8 SVG + 8 TikZ figures in {FIG_DIR}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
