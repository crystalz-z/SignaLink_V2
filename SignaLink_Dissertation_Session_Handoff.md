# SignaLink Dissertation — Session Handoff
**Purpose:** Full context dump of this chat so work can continue in another account/session without re-explaining anything. Paste this whole file as project knowledge / first message context.

**Date of this session:** 7 August 2026 (deadline day)
**Status at end of session:** Landmark pipeline now correctly detects all A–Z, plus `del` and `space` control classes, on-device. This closes the last open technical gap mentioned in `SignaLink_PROJECT_STATE_1.md`.

---

## 1. What this project is

**SignaLink** — Real-Time Sign Language Recognition System for Cross-Platform Mobile Applications. CET300 Final Year Project / dissertation, BSc (Hons) Computer Science, University of Sunderland. Student: Khwa Nyo Thwe (BJ21DX). Supervisor: Myo Myo Than Naing. **Deadline: 7 August 2026.**

A Flutter app that recognises static ASL alphabet letters (A–Z) plus `del`/`space` control gestures in real time, fully on-device (no cloud), targeting affordable Android hardware (ARM Cortex-A55 class).

## 2. Real project-control facts (CONFIRMED — these are genuine signed/dated documents, not hallucinated)

Early in this session I incorrectly flagged the client/NGO details as AI-hallucinated content from a NotebookLM-generated guide. **That was wrong and was retracted.** The user then supplied the actual signed project-control documents, which confirm:

- **Client:** Ms. Sarah Coleman, Accessibility Coordinator, **DeafLink UK** (national charity). Signed proposal 31/03/2026. Three recorded client meetings (10/03, 31/03, 24/04/2026) — requirements gathering, formal sign-off, design review.
- **Supervisor:** Myo Myo Than Naing.
- **Formally agreed FR1–FR5 / NFR1–NFR5** (from the Definitive Brief):
  - FR2 = 26 static letters
  - FR3 = "Gloss Translation" = real-time gesture→text display (not a separate linguistic gloss system)
  - FR4 = fully offline operation
  - **FR5 = Dataset Audit Module (skin-tone/Fitzpatrick-scale bias audit) — client called this "essential."**
  - NFR1 = sub-100ms latency
  - **NFR2 = ≥90% per-class accuracy after INT8 quantisation**
  - NFR5 = privacy by design (GDPR Art. 5(1)(f) — all processing on-device)
  - **C2 constraint (pre-agreed fallback):** if INT8 quantisation drops accuracy below 90%, fallback = quantisation-aware training or FP16/INT8 hybrid — **not** a full architecture change.
- **Original proposed solution per the Brief:** MobileNetV2 CNN + TFLite INT8 quantisation. No landmark-based pipeline exists anywhere in the signed Brief — that was a later, undocumented (in the Brief) pivot.
- Ethics: self-certified via supervisor (Q1/Q2 = Yes, Q3 = No — no vulnerable adults/children). **Flagged contradiction: Q6 ("Full University Ethics Application required?") = Yes, which doesn't follow from Q1–Q3 logic. Needs resolving before Appendix B is finalised — unresolved as of end of session.**
- Skill Audit / Proposal / PACT / Heuristics / Schedule / Supervisor Meeting docs all exist and are legitimate — not yet fully mined for chapter content beyond what's noted below.

### Established literature base (from Definitive Brief Reference List — reuse for continuity, Harvard style)
- Sandler, M. *et al.* (2018) 'MobileNetV2: Inverted Residuals and Linear Bottlenecks', *CVPR 2018*.
- Baihan, A. *et al.* (2024) 'Sign Language Recognition Using Modified Deep Learning Network...', *Scientific Reports*, 14(1). https://doi.org/10.1038/s41598-024-76174-7
- Adeyanju, I.A., Bello, O.O. and Adegboye, M.A. (2021) 'Machine Learning Methods for Sign Language recognition: a Critical Review and Analysis', *Intelligent Systems with Applications*, 12, p. 200056.
- Ahn, H. *et al.* (2023) *Performance Characterization of Using Quantization for DNN Inference on Edge Devices*, ICFEC 2023.
- Fabbrizzi, S. *et al.* (2022) 'A Survey on Bias in Visual Datasets', *Computer Vision and Image Understanding*, 223, p. 103552.
- Lin, F. (2025) *A Comparative Analysis of Flutter and Native Mobile Application Development*.
- European Union (2016) GDPR, Regulation (EU) 2016/679.
- W3C (2018) WCAG 2.1.

### New citations sourced/verified this session (for the dataset/pivot narrative)
- Google AI Edge (2023) *MediaPipe Solutions Guide* — confirms legacy `mp.solutions` support ended 1 March 2023. https://ai.google.dev/edge/mediapipe/solutions/guide
- Google AI Edge (2025) *Issue #6192: mediapipe 0.10.31 for python does not contain mediapipe.solutions*. GitHub. https://github.com/google-ai-edge/mediapipe/issues/6192
- Rejón Pina, D. & Ma, C. (2023) *Automatic Facial Skin-Tone Classifier* [Python package] — candidate tool identified for FR5, not implemented.

## 3. The real scope gap that must be honestly reported (not glossed over)

Two divergences from the signed Brief:

1. **Architecture pivot:** MobileNetV2 CNN → landmark-based Dense NN. This was **not** the pre-agreed C2 fallback (QAT/FP16 hybrid) — it's a different pipeline, motivated by the CNN's real-world accuracy collapsing to ~30% (vs 88.32% validation) due to dataset quality issues (including a verified incorrect "T" sign in `grassknoted/asl-alphabet`), not a quantisation problem. Must be reported as: "the pre-agreed fallback (C2) was superseded by X because Y" — honestly, not implied as QAT.
2. **FR5 (Dataset Audit Module / skin-tone bias audit):** Client called this "essential" and explicitly endorsed it. **Confirmed NOT implemented** — checked `signalink_final_summary.md` and `train_model.py` directly. Only trace: FR5 listed under a "Long-term" future-work bullet with a candidate tool named (`skin-tone-classifier`, Rejón Pina & Ma, 2023), plus a `brightness_range=(0.7, 1.3)` training augmentation that is NOT an audit (just lighting robustness). **Decision from this session: recommended framing = "documented, reasoned deferral"** — write it up honestly in Ch.6/Ch.7 as scoped-but-deprioritised given the 400-hour/deadline constraint, name the candidate tool, move to Future Work. User had not yet given final confirmation on this when the session ended — **resolve this before writing Ch.6/Ch.7.**

## 4. Document-quality issues flagged, not yet fixed

- **Participant Information Sheet** (`bj21dx_CET300_Participant_Information_Sheet.md`) has leftover contradictory content from an unrelated module — references "your own Notion workspace," "CET372 UX Design," and has two contradictory "purpose of study"/"funding" sections (one correct re: SignaLink/DeafLink, one about an unrelated Notion UX study). **Needs cleanup before going into an appendix.**
- **Ethics Form** Q3=No but Q6=Yes contradiction (see above). **Needs resolving/clarifying before Appendix B is written.**
- Neither of these was fixed during this session — user deferred the decision.

## 5. Dissertation formatting rules (CONFIRMED against the actual moderated spec, `Report_Dissertation.pdf`)

- 11pt Arial/Calibri, 1.5 line spacing
- Margins: 3cm left, 2cm right, 2.5cm top/bottom (approx — confirm exact figures against source doc)
- Page numbers from Chapter 1 onward
- Harvard referencing throughout
- Third-person, passive voice, past tense
- Figure/table captions: bold italic, centred, underneath the figure, numbered by chapter (e.g. Table 5.1)
- Word count: ~6,000 body (max 8,000)
- Appendices lettered A–I (Programme Route; Schedule; Meeting Minutes; PACT/Heuristics; [gap]; Development documentation; Testing logs; Evaluation docs; User Guide — exact lettering TBC, cross-check `Report_Dissertation.pdf`)

## 6. Chapter status — what's safe to write vs blocked (as of end of session)

### Fully safe / done or startable now, independent of system state
| Item | Status |
|---|---|
| Title Page | Not yet drafted, but content confirmed (title, name, degree, university, 2026) |
| Ch.1 Introduction | Not yet drafted — client, problem context, aim all sourced from Brief, ready to write |
| Ch.2 Literature/Dataset Review | **In progress at session end — was about to be written when session ended.** Framing agreed: must cover the Brief's original MobileNetV2/quantisation literature case (for continuity, don't contradict) AND critically extend into the dataset-quality problem (`grassknoted` T-sign issue) and MediaPipe legacy-API deprecation that justify the later pivot |
| Ch.3 Requirements Analysis | Not yet drafted — FR/NFR tables, SEPLi, PACT/Heuristics, methodology — all sourced from signed docs |
| Ch.5 — Debugging/Challenges log | **DRAFTED IN FULL this session** (see Section 7 below) — ~850 words, Table 5.1 summary, Harvard cites |
| Ch.5 — CNN Pipeline subsection | Not yet drafted here, but all source material exists in `SignaLink_PROJECT_STATE_1.md` / `train_model.py` / `convert_to_tflite.py` (88.32% validation, ~30% real-world, root-cause = dataset quality) |
| Ch.5 — Landmark Methodology subsection | Not yet drafted here, but source material exists (extraction, "nothing"-class design decision, 29,306 rows/28 classes, 100% validation accuracy flagged as optimistic) — **now needs updating: A–Z + del + space all confirmed detecting correctly as of this message, so this subsection's caveats may need softening** |
| Acknowledgements | Not drafted — trivial |
| Appendix A, D | Programme Route + PACT/Heuristics — already exist as source docs, just need formatting into appendix |
| Appendix C | Brief/Schedule/meeting minutes — already exist |
| Appendix F | Development documentation — build/error logs referenced in the debugging chapter, growing but nothing blocks finalising |

### Structure now, fill in numbers last
| Item | Blocker |
|---|---|
| Ch.4 Design | Architecture rationale safe now; UI screenshots need final app state confirmed |
| Ch.5 — Flutter Integration subsection | Depends on final shipped package (`hand_landmarker` per latest revert) and whether Hive persistence/settings wiring landed — **given A–Z+del+space now confirmed working, this may now be unblocked or close to it** |
| Ch.7 Conclusions | Contribution paragraph draftable now; Limitations/Future Work need final FR5 decision and final bug status |

### Cannot start until system fully tested — last-night items
| Item | Blocker |
|---|---|
| Ch.5 — Technical Testing Results (latency/accuracy tables) | Needs live-test data — **may now be startable if device testing has begun, given A–Z+del+space detection confirmed** |
| Ch.6 Evaluation (entire chapter) | NFR validation, critical self-appraisal, CNN-vs-landmark comparison — needs real numbers |
| Abstract | Write dead last, after everything else is final |
| Table of Contents/Figures | Auto-generate last |
| Appendix G (raw testing logs) | Needs actual test sessions |
| Appendix H (evaluation docs) | Depends on UAT + FR5 decision |
| Appendix I (User Guide) | Needs stable final app |
| Appendix B (Ethics) | Blocked on Q3/Q6 contradiction, independent of code |

## 7. Content already drafted verbatim this session (Ch.5 subsection — ready to paste in)

> **Note:** this was drafted BEFORE this message confirming full A–Z+del+space detection. It should still be accurate (documents past debugging events that don't change), but re-verify Section 5.X.4/5.X.5's framing still holds now that testing is further along.

Full section title: **"5.X Development Environment and Toolchain Challenges"**

Subsections drafted:
- 5.X.1 Machine Learning Environment (Kaggle/Python) — MediaPipe legacy API removal, TensorFlow/protobuf conflict, pinned `mediapipe==0.10.14`; Kaggle session data-loss fix
- 5.X.2 Android SDK/NDK Toolchain — missing `source.properties`, SDK Manager download corruption + extraction nesting fix
- 5.X.3 Flutter Build Environment — stale `flutter.bat.lock`, Windows Defender re-scanning `dart.exe`
- 5.X.4 The ARM64/x86_64 Architecture Wall — `hand_landmarker` AAR is ARM-only (`arm64-v8a`/`armeabi-v7a`, confirmed via AAR inspection), QEMU2 refuses ARM64-on-x86_64 emulation; temporary migration to `hand_detection` (pixel-space vs normalised-space landmark difference discovered via source inspection); `hand_detection` abandoned due to `dartcv4` build-hook bug (unquoted paths break on Windows usernames with spaces); reverted to `hand_landmarker`, unblocked via physical Samsung Galaxy Tab A7 Lite hardware
- 5.X.5 Summary — Table 5.1, full issue/root-cause/resolution table
- Harvard references for this section: Google AI Edge (2023), Google AI Edge (2025) — both listed above

*(Full prose was delivered in-chat earlier in this session — if not preserved elsewhere, ask the new session to regenerate from this outline plus `SignaLink_PROJECT_STATE_1.md`, since all source facts are captured above.)*

## 8. Immediate next steps for the new session

1. **First, tell the new Claude:** landmark pipeline now correctly detects all A–Z plus `del`/`space` — get the exact latest accuracy/testing numbers if available, since this may unblock Ch.5 Flutter Integration and Ch.5 Technical Testing Results sooner than expected.
2. Resolve the two parked decisions:
   - FR5 framing (documented deferral, recommended, vs. attempting a last-minute build)
   - Ethics Form Q3/Q6 contradiction + Participant Info Sheet cleanup
3. Resume writing at **Chapter 2 (Literature/Dataset Review)** — this was next in the queue, framing already agreed (extend Brief's lit review into dataset-quality/pivot justification without contradicting it).
4. Continue down the "safe now" list in Section 6 above: Ch.1 → Ch.2 → Ch.3 → Ch.5 (CNN + landmark subsections) → Ch.4 rationale → Ch.5 Flutter Integration (likely now unblocked) → Ch.7 skeleton.
5. Hold Ch.6 Evaluation and Abstract until final testing is fully wrapped.

## 9. User working preferences (for the new Claude to match)
- Concise, direct responses — skip restating questions/preamble — but never at the cost of technical accuracy or code correctness.
- When debugging: don't guess — verify via search or ask one clarifying question.
- Give step-by-step instructions for unfamiliar tools/setup; don't over-explain familiar patterns.
- Push back honestly on low-value or risky ideas, especially under deadline pressure.
- Default to copy-pasteable code/commands directly.
- Treats Claude as a senior technical collaborator with authority to flag risks and make calls, not just execute requests verbatim.
