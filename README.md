# Papers by Jioh Jung (정지오)

**Author:** Jioh Jung (`정지오`), Sungkyunkwan University (`성균관대학교`) — `ziozzang@skku.edu`

> **Personal Research Disclaimer (개인 연구 고지):**
> All papers, technical notes, datasets, and formal proofs in this repository are conducted and published independently as **personal research** (`개인 연구`). Institutional affiliation (Sungkyunkwan University) is listed solely for academic author identification and does not represent an official position or endorsement of the institution.

---

## 1. arXiv Preprints (`arXiv-ed`)

### *De AI corporis fabrica: Libri Quattuor — Neo Vesalius*

1. ***Liber I* — [`arXiv:2612.33896`](https://arxiv.org/abs/2612.33896)** — *How Inference Changes LLMs from Black Box to White Box: Unified-Memory Prototyping, Zero-Patch vLLM and SGLang Plug-ins, and Cross-Engine Equivalence* (December 2026)
2. ***Liber II* — [`arXiv:2612.33897`](https://arxiv.org/abs/2612.33897)** — *Shared Maps, Thin Veneers, and Pinpoint Switches: The Internal Geometry of Meaning, Alignment, and Surgical Control in Language Models* (December 2026)

---

## 2. Independent Technical Notes & Critiques (`non-arxived/`)

Focused critiques, benchmark diagnostics, Lean 4 formal notes, and compact reproducible datasets that apply phenomenological white-box mechanisms without occupying standalone arXiv monograph slots:

- **[`non-arxived/2026-12-30-phenomenological-whitebox-critique-of-findecide/`](./non-arxived/2026-12-30-phenomenological-whitebox-critique-of-findecide/)**
  - **Title (EN):** *Why Black-Box Decision Benchmarking Is Already Outdated: A Phenomenological White-Box Critique of FinDecide (`arXiv:2612.40210`)*
  - **Title (KO):** *블랙박스 결정 모델 벤치마크는 왜 이미 낡았는가: 현상학적 화이트박스 관점에서 본 FinDecide(`arXiv:2612.40210`) 비판과 해부*
  - **Contents:** English & Korean PDFs (`2026-12-30-phenomenological-whitebox-critique-of-findecide.pdf`, `..._ko.pdf`), Markdown editions (`.md`, `_ko.md`), explanatory diagrams & empirical charts (`figures/`), curated financial diagnostic dataset excerpt (`data/kofin_wb_critique_excerpt.json`), and zero-dependency `Lean 4` (`v4.24.0`, `23` theorems, `0 sorry`) formal proof package (`lean4/`).

---

## 3. Citation Guidance (인용 가이드)

### A. Citing Published arXiv Papers (`권장: 정식 arXiv 논문 인용`)

Whenever citing core white-box inference mechanisms, zero-patch serving taps (`mlxcel` / `livectl`), mid-layer semantic manifolds (`0.55L`–`0.75L`), thin terminal alignment/logit veneers, or pinpoint activation switches from *De AI corporis fabrica: Libri Quattuor — Neo Vesalius*, please cite the canonical **arXiv preprints** (*Liber I* / *Liber II*) directly:

```bibtex
@article{jung2026inference,
  title   = {How Inference Changes {LLMs} from Black Box to White Box: Unified-Memory Prototyping, Zero-Patch {vLLM} and {SGLang} Plug-ins, and Cross-Engine Equivalence},
  author  = {Jung, Jioh},
  journal = {arXiv preprint arXiv:2612.33896},
  note    = {De AI corporis fabrica: Libri Quattuor --- Neo Vesalius (Liber I)},
  url     = {https://arxiv.org/abs/2612.33896},
  year    = {2026}
}

@article{jung2026shared,
  title   = {Shared Maps, Thin Veneers, and Pinpoint Switches: The Internal Geometry of Meaning, Alignment, and Surgical Control in Language Models},
  author  = {Jung, Jioh},
  journal = {arXiv preprint arXiv:2612.33897},
  note    = {De AI corporis fabrica: Libri Quattuor --- Neo Vesalius (Liber II)},
  url     = {https://arxiv.org/abs/2612.33897},
  year    = {2026}
}
```

### B. Citing `non-arxived/` Technical Notes & Datasets (`비-arXiv 기술 노트 및 발췌 데이터셋 인용`)

Documents under [`non-arxived/`](./non-arxived/) are **public non-arXiv technical notes** (`@misc` / technical report format). When referencing a critique note, its Lean 4 formal proof module, or its excerpted diagnostic dataset, please cite it explicitly as an independent technical note with its permanent GitHub path and date (alongside the underlying arXiv preprints above where appropriate):

```bibtex
@misc{jung2026findecide_critique,
  title        = {Why Black-Box Decision Benchmarking Is Already Outdated: A Phenomenological White-Box Critique of {FinDecide} (arXiv:2612.40210)},
  author       = {Jung, Jioh},
  year         = {2026},
  month        = dec,
  note         = {Independent personal research technical note (non-arxived), Sungkyunkwan University},
  howpublished = {\url{https://github.com/ziozzang/papers/tree/main/non-arxived/2026-12-30-phenomenological-whitebox-critique-of-findecide}}
}
```

- **Korean Citation Guideline (국문 인용 안내):**
  1. 화이트박스 추론 탭(`mlxcel`/`livectl`), 중간층 공유 의미 지도, 얇은 표면 정렬·로짓 베니어, 핀포인트 스위치 등 **핵심 이론·시스템 근거를 인용할 때**는 반드시 정식 공개된 **`arXiv:2612.33896`** 및 **`arXiv:2612.33897`** 을 주 인용문헌으로 사용해 주십시오.
  2. `non-arxived/` 하위 문서는 arXiv 슬롯을 별도로 소비하지 않는 **독립 기술 백서·비판 노트(Non-arXived Technical Note)** 입니다. 해당 노트의 분석 결과·발췌 데이터셋·Lean 4 증명을 인용할 때는 `@article`(정식 학술지/arXiv) 대신 위의 `@misc` 형식과 날짜가 명시된 영구 URL을 표기해 주시기 바랍니다.

---

## 4. Contact, Collaboration & Resource Sponsorship (문의·연구 협업 및 리소스 후원)

- **Questions & Research Collaboration:** Questions, technical discussions, critiques, and research collaboration proposals are always welcome.
- **Compute & Token Resource Sponsorship:** As all works here are conducted in an **independent personal researcher** capacity without dedicated institutional grant funding, compute (GPU/cloud credits) or API token sponsorships supporting larger-scale white-box mechanistic experiments are also warmly open.
- **Contact:** **Jioh Jung (`정지오`)** — [`ziozzang@skku.edu`](mailto:ziozzang@skku.edu)

---

- **질문 및 연구 협업 안내:** 논문·기술 노트에 관한 질문, 학술적 토론, 후속 공동 연구 및 기술 협업 제안은 언제나 열려 있습니다.
- **개인 연구자 컴퓨팅·토큰 리소스 후원 안내:** 본 저장소의 연구들은 별도의 기관 연구비 지원 없이 **독립 개인 연구자(Independent Personal Researcher)** 자격으로 수행되고 있으므로, 대규모 화이트박스 메커니즘 실험을 위한 GPU/클라우드 컴퓨팅 자원이나 API 토큰 리소스 후원 제안 역시 열려 있습니다.
- **연락처:** [`ziozzang@skku.edu`](mailto:ziozzang@skku.edu) 로 편하게 메일 주시기 바랍니다.
