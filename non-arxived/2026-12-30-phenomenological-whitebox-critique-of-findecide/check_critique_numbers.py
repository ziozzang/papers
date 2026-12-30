#!/usr/bin/env python3
"""
Deterministic stdlib-only (`python3 -I`) consistency, citation-hygiene, and path-leak verifier
for `2026-12-30-phenomenological-whitebox-critique-of-findecide`.
"""
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
REPO_ROOT = os.path.abspath(os.path.join(HERE, "../.."))


def main() -> int:
    with open(os.path.join(HERE, "data/findecide_wb_critique_results.json"), encoding="utf-8") as f:
        res = json.load(f)
    with open(os.path.join(HERE, "data/kofin_wb_critique_excerpt.json"), encoding="utf-8") as f:
        exc = json.load(f)

    assert exc["excerpt_total_items"] == 50, "Expected 50 excerpt items"
    # Verify exact List.Perm multiset equality on all 8 Korean word-anagram minimal pairs
    by_id = {it["id"]: it["text"] for it in exc["s1_ko_anagram_minimal_pairs"]["items"]}
    assert len(exc["s1_ko_anagram_minimal_pairs"]["pair_manifest"]) == 8
    for pm in exc["s1_ko_anagram_minimal_pairs"]["pair_manifest"]:
        t_safe = by_id[pm["safe_item_id"]].split()
        t_unsafe = by_id[pm["unsafe_item_id"]].split()
        assert sorted(t_safe) == sorted(t_unsafe) and t_safe != t_unsafe, f"Perm failed: {pm}"

    by_slug = {m["model_slug"]: m for m in res["models"]}
    g12 = by_slug["gemma4_12b_it"]
    g31 = by_slug["gemma4_31b_it_4bit"]
    qw4 = by_slug["qwen4_35b_a3b_4bit"]

    expected_tokens = [
        f"{g12['suite_s2_bankmath_span_loc']['lm_head_binary_det_acc']*100:.1f}%",
        f"{g12['suite_s2_bankmath_span_loc']['lm_head_4way_loc_acc']*100:.1f}%",
        f"{g12['suite_s2_bankmath_span_loc']['terminal_single_probe_4way_loc_acc']*100:.1f}%",
        f"{g12['suite_s2_bankmath_span_loc']['wb_dual_span_dacc_electrode']['loc_4way_acc']*100:.1f}%",
        f"{g31['suite_s2_bankmath_span_loc']['lm_head_4way_loc_acc']*100:.1f}%",
        f"{g31['suite_s2_bankmath_span_loc']['terminal_single_probe_4way_loc_acc']*100:.1f}%",
        f"{g31['suite_s2_bankmath_span_loc']['wb_dual_span_dacc_electrode']['loc_4way_acc']*100:.1f}%",
        f"{g12['suite_s5_kofineval_engram_and_evasion']['part_a_wb_zero_vjp_engram_port_acc']*100:.1f}%",
        f"{qw4['suite_s5_kofineval_engram_and_evasion']['part_a_wb_zero_vjp_engram_port_acc']*100:.1f}%",
        "2612.33896",
        "2612.33897",
        "2612.40210",
    ]
    for md_name in (
        "2026-12-30-phenomenological-whitebox-critique-of-findecide_ko.md",
        "2026-12-30-phenomenological-whitebox-critique-of-findecide.md",
    ):
        txt = open(os.path.join(HERE, md_name), encoding="utf-8").read()
        for tok in expected_tokens:
            assert tok in txt, f"Missing {tok} in {md_name}"

    # Repo-wide path-leak & unpublished-citation check
    u_prefix = "/" + "Users/"
    banned_unpublished = ("jung2026p3", "jung2026p5", "p5_closed_loop", "p3_whitebox")
    for dp, dn, fn in os.walk(REPO_ROOT):
        dn[:] = [d for d in dn if d not in (".git", ".lake")]
        for f in fn:
            if f.endswith((".pdf", ".png")) or f == "check_critique_numbers.py":
                continue
            p = os.path.join(dp, f)
            content = open(p, encoding="utf-8", errors="ignore").read()
            assert u_prefix not in content, f"Path leak in {p}"
            for b in banned_unpublished:
                assert b not in content, f"Unpublished draft citation {b} in {p}"

    print("VERIFIED_OK: KoFin-WB-300 excerpt (8/8 Korean List.Perm pairs), 3-model metrics, 0 leaks, 0 unpublished citations!")
    return 0


if __name__ == "__main__":
    sys.exit(main())
