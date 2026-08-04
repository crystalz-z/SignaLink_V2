# SignaLink — Technical Summary & Development Log

## Project Overview
**SignaLink** is a cross-platform Flutter application performing real-time, fully offline ASL alphabet recognition using Edge AI (TensorFlow Lite). Built as a CET300 Final Year Project targeting 80%+ distinction.

**Tech Stack:** Flutter + Riverpod · Python/TensorFlow/Keras · TensorFlow Lite · camera package · Kaggle (training) · VS Code + Claude Code (development)

---

## Architecture (Critical Design Decision)
Python and Flutter are **never connected at runtime**. Python runs once offline to produce two static files bundled as Flutter assets:

```
Python Pipeline (one-time)          Flutter App (runtime, on-device)
─────────────────────────           ────────────────────────────────
train_model.py                      
  → signalink_asl_model.keras       
  → convert_to_tflite.py            
    → signalink_model_fp16.tflite ──→ assets/model/ → tflite_flutter
    → signalink_model_int8.tflite ──→ assets/model/ → loaded locally
    → class_indices.json          ──→ assets/model/ → label mapping
```

This architecture makes the "100% Offline" claim literally true — zero network calls at runtime.

---

## AI Training Pipeline

### Dataset
| Dataset | Purpose | Size |
|---------|---------|------|
| `grassknoted/asl-alphabet` (Kaggle) | Training | 87,000 images, 29 classes |
| `danrasband/asl-alphabet-test` (Kaggle) | Held-out evaluation only | ~900 images, noisy backgrounds |

**29 classes:** A–Z + `del`, `nothing`, `space`

Class index mapping (from `class_indices.json`):
```json
{"A": 0, "B": 1, ..., "Z": 25, "del": 26, "nothing": 27, "space": 28}
```

### Model Architecture
- **Base:** MobileNetV2 (pretrained ImageNet weights, frozen in Stage 1)
- **Head:** GlobalAveragePooling2D → Dropout(0.3) → Dense(256, relu) → Dropout(0.3) → Dense(128, relu) → Dropout(0.2) → Dense(29, softmax)
- **Training:** Two-stage freeze→fine-tune transfer learning

### Training Configuration
```python
IMG_SIZE = (224, 224)
BATCH_SIZE = 32
EPOCHS_HEAD = 6        # Stage 1: head only, base frozen
EPOCHS_FINE_TUNE = 6   # Stage 2: top 50 base layers unfrozen
OPTIMIZER_HEAD = Adam(lr=1e-3)
OPTIMIZER_FINETUNE = Adam(lr=5e-6)
```

### Data Augmentation
```python
rotation_range=25, zoom_range=0.2,
width_shift_range=0.15, height_shift_range=0.15,
shear_range=0.15, brightness_range=(0.5, 1.5),
horizontal_flip=False  # Never flip — ASL handedness matters
```
`horizontal_flip=False` is a deliberate research decision: ASL letters are handedness-dependent.

### Training Results
| Stage | Train Accuracy | Val Accuracy | Val Loss |
|-------|---------------|-------------|----------|
| Stage 1 (Epoch 6) | 95.93% | 88.32% | 0.359 |
| Stage 2 (Epoch 5) | 95.93% | 88.32% | 0.359 |

**Note:** Second training run with enhanced augmentation produced 88.32% val accuracy vs 88.65% from first run — marginal difference within noise, confirming the accuracy ceiling is dataset-driven, not architecture/augmentation driven.

### TFLite Conversion
Both quantization variants produced for dissertation FP16 vs INT8 comparison:

| Model | Size | Quantization | Notes |
|-------|------|-------------|-------|
| `signalink_model_fp16.tflite` | 4.8 MB | FP16 | Half-precision, no calibration needed |
| `signalink_model_int8.tflite` | 2.9 MB | INT8 | Full integer, calibrated on 200 training samples |

---

## Flutter Application

### 13 Screens (all built and wired)
| Category | Screens |
|---------|---------|
| Foundation | Splash (4-page carousel), Camera Permission, Home |
| Core AI | Loading AI, Recognition, Recognition Success, Camera Error |
| Supporting | History, Settings, About, Help, Model Information, Profile |
| New | Learn Signs (29-class flashcard grid), User Guide |

### State Management
Riverpod `StateProvider` for theme mode — enables free light/dark switching across all screens without any screen-level changes.

### Design System
```dart
// Core colors (dark navy theme)
Primary:    #62DCC3 (Teal)
Background: #07192F (Deep Navy)
Cards:      #1C2D43 (Dark Card)
Nav Bar:    #10243B (Navy Bar)
Success:    #04D89A (Green)
Warning:    #F3A739 (Amber)
Error:      #F05252 (Red)
```

**Rule:** No hardcoded colors anywhere in widgets. All colors flow through `Theme.of(context)` — this is what makes light/dark mode automatic.

### Bottom Navigation (5-tab custom)
```
[Home] [Learn] [⬤ SCAN] [History] [Settings]
                floating
                circular
                teal FAB
```
Uses `Stack` widget — not `BottomNavigationBar` — to achieve the raised circular center button effect.

### Recognition Pipeline (current implementation)
```
CameraImage (YUV420)
  → RGB conversion (manual YUV→RGB)
  → Resize to 224×224 (image package)
  → uint8 bytes (0-255, no normalization in Dart)
  → TFLite INT8 interpreter (quantization scale embedded in model)
  → 29-value float output array
  → class_indices.json reverse map → predicted letter
  → Capture gate: 90% confidence sustained 1.5s → log to history
```

**Threading:** All preprocessing and inference run via `compute()` on background isolate. Throttled to one inference per 250ms. UI thread never blocked.

---

## Known Issues & Limitations

### Real-World Accuracy Gap
| Metric | Value |
|--------|-------|
| Validation accuracy (clean dataset) | 88.32% |
| Real-world accuracy (held-out noisy set) | ~30-35% |

**Root cause:** Training dataset (`grassknoted/asl-alphabet`) consists primarily of one signer under studio conditions (uniform background, controlled lighting). Model learns session-specific visual cues rather than generalizable handshape geometry.

**Confusion clusters identified:**
- M/N (differ only by thumb placement)
- T/L/Y (similar fist-plus-thumb silhouette)

This is a **dataset limitation**, not a model architecture or code bug. The pipeline is verified correct end-to-end.

### Preprocessing Investigation
Tested both `rescale=1/255` and `mobilenet_v2.preprocess_input` training variants:
- `rescale=1/255` → 32.5% real-world accuracy
- `mobilenet_v2.preprocess_input` → 20% real-world accuracy

Original `rescale=1/255` training is superior. Current deployed model uses this.

Dart inference code correctly passes raw uint8 (0-255) to the INT8 interpreter. The interpreter's embedded quantization parameters (`scale=1/255, zero_point=0`) handle the float conversion internally — no manual normalization needed in Dart.

---

## Infrastructure & Tooling

### Training Platform Decision
Moved from **Google Colab** to **Kaggle Notebooks** after multiple data-loss incidents:

| Platform | Issue |
|---------|-------|
| Colab | Session-dependent: files lost when browser tab closed/runtime reset |
| Kaggle "Save & Run All" | Background execution on Kaggle servers, immune to local disconnects |

**Key lesson:** Kaggle's "Save & Run All (Commit)" runs fully server-side — closing the browser tab has zero effect on the training run.

### Checkpoint System
After a costly training loss incident, added per-epoch checkpointing:
```python
ModelCheckpoint(filepath=CHECKPOINT_PATH, save_freq="epoch")
# + progress.json tracking stage completion
# → resume from last completed epoch on restart, not from scratch
```

### Disk Management
C: drive reached critical levels (~248MB free) during development. Primary causes:
- Android emulator AVD files (~15GB)
- Gradle build caches (~5GB)
- Downloaded installer archives (~40GB in Downloads)

Recovered ~25GB through targeted cleanup. Gradle cache auto-regenerates on next build.

---

## Future Work (Dissertation Section)

### Immediate Improvement: MediaPipe Hand Landmarks
Replace raw-pixel CNN classification with landmark-based classification:
1. Extract 21 hand landmarks (x,y,z) via MediaPipe Hands
2. Normalize relative to wrist position (translation/scale invariant)
3. Flatten to 63 float features
4. Train lightweight neural network (63→256→128→29) or Random Forest

**Expected benefit:** Invariant to background, lighting, skin tone — addresses all identified real-world accuracy failure modes.

### Word & Sentence Recognition
ASL words involve movement over time — fundamentally different from static frame classification. Requires:
- Sequence models (LSTM/Transformer on per-frame CNN features, or 3D CNN)
- Video datasets: WLASL (Li et al., 2020) ~21,000 clips, MS-ASL (Joze & Koller, 2019)
- Sentence-level: non-manual markers (facial expression, eyebrow raise)

### Skin-Tone Diversity Audit
Current dataset skews toward lighter skin tones (documented limitation in hand-gesture ML datasets). Formal audit using `skin-tone-classifier` (Rejón Pina & Ma, 2023) attempted — limited by tool's face-detection requirement vs hand-only images.

---

## Harvard Citations

- Sandler, M. et al. (2018) 'MobileNetV2: Inverted Residuals and Linear Bottlenecks', *CVPR 2018*.
- Yosinski, J. et al. (2014) 'How transferable are features in deep neural networks?', *NeurIPS 2014*.
- Li, D. et al. (2020) 'Word-level Deep Sign Language Recognition from Video', *WACV 2020*.
- Joze, H.R.V. and Koller, O. (2019) 'MS-ASL: A Large-Scale Data Set for ASL', *BMVC 2019*.
- Rejón Pina, D. and Ma, C. (2023) *Automatic Facial Skin-Tone Classifier* [skin-tone-classifier package].
- Kaggle dataset: grassknoted, *ASL Alphabet* [dataset]. Available at: kaggle.com/datasets/grassknoted/asl-alphabet
- Kaggle dataset: Rasband, D., *ASL Alphabet Test* [dataset]. Available at: kaggle.com/datasets/danrasband/asl-alphabet-test
