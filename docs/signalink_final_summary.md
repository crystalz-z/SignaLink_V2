# SignaLink — Finalized Technical Summary
**Title:** SignaLink: Real-Time Sign Language Recognition System for Cross-Platform Mobile Applications  
**Stack:** Flutter · Riverpod · Python · TensorFlow/Keras · TensorFlow Lite · MediaPipe · Kaggle  
**Platforms:** Android (primary) + Windows Desktop (secondary)  
**Deadline:** August 7, 2026

---

## 1. System Architecture

### Core Principle
Python pipeline runs **once offline** → produces static assets → bundled into Flutter app.  
**Zero network calls at runtime = "100% Offline" claim is architecturally true.**

```
OFFLINE (Python)                    ON-DEVICE (Flutter Runtime)
────────────────                    ───────────────────────────
train_model.py                      
convert_to_tflite.py                
  → *.tflite ─────── copy ────────→ assets/model/*.tflite
  → class_indices.json / ──────────→ assets/model/class_indices.json
    landmark_labels.json            
                                    Platform detection at runtime:
                                    Android → MediaPipe pipeline
                                    Windows → TFLite CNN pipeline
```

### Dual-Pipeline Architecture (Cross-Platform Solution)
```dart
// runtime/recognition_router.dart
if (Platform.isAndroid || Platform.isIOS) {
  return MediaPipePipeline();   // landmark-based, high accuracy
} else {
  return TFLiteCNNPipeline();   // image-based, Windows compatible
}
```

---

## 2. Pipeline A — TFLite CNN (Windows + Android fallback)

### Model: MobileNetV2 (confirmed)
```
Input: 224×224×3 RGB image (uint8, 0-255)
Base:  MobileNetV2 (ImageNet pretrained, frozen Stage 1)
Head:  GlobalAveragePooling2D
       → Dropout(0.3) → Dense(256, relu)
       → Dropout(0.3) → Dense(128, relu)  
       → Dropout(0.2) → Dense(29, softmax)
Output: 29-class probability distribution
```

### Training Configuration
```python
IMG_SIZE = (224, 224)
BATCH_SIZE = 32
EPOCHS_HEAD = 6        # base frozen, head only
EPOCHS_FINE_TUNE = 6   # top 50 MobileNetV2 layers unfrozen
LR_HEAD = 1e-3
LR_FINETUNE = 5e-6

# Augmentation (key decisions documented)
rotation_range=25, shear_range=0.15, zoom_range=0.2,
brightness_range=(0.5, 1.5),
horizontal_flip=False  # NEVER flip — ASL handedness is meaningful
```

### Training Results
| Stage | Train Acc | Val Acc | Val Loss |
|-------|-----------|---------|----------|
| Stage 1 (Epoch 6) | 95.93% | 88.32% | 0.359 |
| Stage 2 (Epoch 6) | 95.93% | 88.32% | 0.359 |

### TFLite Exports
| File | Size | Method |
|------|------|--------|
| `signalink_model_fp16.tflite` | 4.8 MB | FP16 quantization |
| `signalink_model_int8.tflite` | 2.9 MB | INT8 full integer |

### Class Index Mapping
```json
{"A":0,"B":1,...,"Z":25,"del":26,"nothing":27,"space":28}
```
Built as reverse map at runtime from `class_indices.json`. Never hardcoded.

### Flutter Inference (Windows + Android)
```
CameraImage (YUV420)
→ manual YUV→RGB conversion
→ resize 224×224 (image package)
→ uint8 bytes passed to interpreter (no Dart normalization)
→ interpreter applies scale=1/255 internally (INT8 quantization)
→ 29-float output → argmax → class_indices reverse map → letter
→ capture gate: 90% confidence sustained 1.5s → log to history
```
Threading: `compute()` isolate. Throttled: 250ms per inference.

### Real-World Accuracy Gap
| Context | Accuracy |
|---------|----------|
| Validation (clean dataset) | 88.32% |
| Real-world (diverse users) | ~30-35% |

**Root cause:** `grassknoted/asl-alphabet` = single signer, studio conditions.  
**Known confusion pairs:** M/N (thumb placement), T/L/Y (fist silhouette).  
**Fix:** Better dataset + MediaPipe pipeline (see below).

---

## 3. Pipeline B — MediaPipe Hands (Android/iOS)

### Why MediaPipe Solves the Accuracy Gap
CNN classifies raw pixels → sensitive to background, lighting, skin tone.  
MediaPipe extracts hand skeleton → invariant to all visual noise.

### How It Works
```
CameraImage
→ google_mlkit_hands (MediaPipe under the hood)
→ 21 hand landmarks (x, y, z per joint)
→ normalize relative to wrist (landmark 0) — scale/translation invariant
→ flatten to 63 float features
→ small TFLite NN (63→256→128→29) → predicted letter
```

### Python: Landmark Extraction for Training
```python
import cv2, mediapipe as mp, numpy as np

mp_hands = mp.solutions.hands
with mp_hands.Hands(static_image_mode=True, max_num_hands=1,
                    min_detection_confidence=0.5) as hands:
    for label in sorted(os.listdir(TRAIN_DIR)):
        for fname in os.listdir(f"{TRAIN_DIR}/{label}"):
            img = cv2.imread(path)
            rgb = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
            result = hands.process(rgb)
            if result.multi_hand_landmarks:
                lm = result.multi_hand_landmarks[0].landmark
                # Normalize to wrist
                features = []
                for p in lm:
                    features.extend([p.x-lm[0].x, p.y-lm[0].y, p.z-lm[0].z])
                # 63 features total saved to CSV
```

### Landmark NN Architecture
```python
model = Sequential([
    Dense(256, activation='relu', input_shape=(63,)),
    Dropout(0.3),
    Dense(128, activation='relu'),
    Dropout(0.2),
    Dense(29, activation='softmax')
])
# Trains in minutes (not hours) — no GPU required
# Output: landmark_model.tflite (<500KB)
# Label map: landmark_labels.json {0: "A", 1: "B", ...}
```

### Flutter: MediaPipe Integration (Android only)
```yaml
# pubspec.yaml
google_mlkit_hands: ^0.x.x  # Android/iOS only — no Windows support
```
```dart
// lib/services/mediapipe_service.dart
final handLandmarker = HandLandmarker.build(...);
final result = await handLandmarker.processImage(inputImage);
final landmarks = result.landmarks[0]; // 21 points
final features = normalizeLandmarks(landmarks); // 63 floats
final prediction = landmarkTFLiteService.run(features);
```

### Platform Limitation (Important)
`google_mlkit_hands` = **Android/iOS only**.  
Windows MediaPipe requires Python + OpenCV — not available in Flutter.  
**Solution:** Dual-pipeline with platform detection (see Section 1).

### OpenCV Role
- **Python training:** Yes — `cv2.imread()`, `cv2.cvtColor()` for landmark extraction
- **Flutter app:** Not needed — `image` package handles all frame processing
- **Windows Flutter:** OpenCV Flutter packages exist but are experimental

---

## 4. Dataset Strategy

### Current Problem
`grassknoted/asl-alphabet` (87,000 images, 1 signer, studio) →  
model learns signer-specific cues, not ASL handshape geometry.

### Recommended Datasets (Kaggle)
| Dataset | Slug | Why Better |
|---------|------|-----------|
| Synthetic ASL | `lexset/synthetic-asl-alphabet` | Computer-generated, diverse skin tones/backgrounds, no signer bias |
| Multi-signer ASL | `ayuraj/asl-dataset` | Multiple signers, realistic conditions |
| Current (training) | `grassknoted/asl-alphabet` | Largest, good for pretraining |

### Recommended Training Strategy
```
Phase 1: Train on grassknoted (87k images) — good base features
Phase 2: Fine-tune on lexset synthetic (diverse conditions) — generalization
Phase 3: MediaPipe landmark extraction on combined dataset — highest accuracy
```

### Download Commands (Kaggle)
```bash
kaggle datasets download -d lexset/synthetic-asl-alphabet -p dataset --unzip
kaggle datasets download -d ayuraj/asl-dataset -p dataset --unzip
```

---

## 5. Flutter Application

### 13 + 2 Screens
| Category | Screens |
|----------|---------|
| Foundation | Splash (4-page carousel), Camera Permission, Home |
| Core AI | Loading AI, Recognition, Recognition Success, Camera Error |
| Supporting | History, Settings, About, Help, Model Information, Profile |
| New | Learn Signs (29-class grid from class_indices.json), User Guide |

### Bottom Navigation (5-tab custom Stack)
```
[Home] [Learn] [⬤ SCAN] [History] [Settings]
                floating circular teal FAB
```

### Key Design Decisions
- No hardcoded colors — all via `Theme.of(context)` → free light/dark mode
- Dark theme: `#07192F` bg · `#1C2D43` cards · `#62DCC3` teal · `#10243B` nav
- Riverpod `StateProvider` for theme mode
- `compute()` isolate for inference — UI thread never blocked
- Capture gate: 90% confidence × 1.5s sustained → prevents false captures

### Sentence Building Feature
```
"space" class → append space
"del" class   → remove last character  
"nothing"     → no action (idle state)
Clear button  → reset sentence
Save button   → write to history
```

---

## 6. Infrastructure & Lessons Learned

### Training Platform: Kaggle (not Colab)
| Issue | Colab | Kaggle Commit |
|-------|-------|---------------|
| Session dependency | Files lost on disconnect | Runs server-side, immune to disconnects |
| GPU quota | Shared, exhausted quickly | 30hr/week separate quota |
| Output persistence | Lost if tab closes | Saved as version output permanently |

**Key rule:** Always use "Save & Run All (Commit)" — never interactive sessions for real training.

### Checkpoint System (after data-loss incident)
```python
ModelCheckpoint(filepath=CHECKPOINT_PATH, save_freq="epoch")
# + progress.json: {"stage1_done": true/false, "stage2_done": true/false}
# Resume from last epoch on restart, never retrain from scratch
```

### Preprocessing (confirmed correct)
```
Training: rescale=1/255 (images normalized 0-1 for Keras)
Inference: raw uint8 0-255 → INT8 interpreter
           interpreter scale=1/255 applied internally
           NO manual normalization in Dart — this is correct
```
Tested `mobilenet_v2.preprocess_input` variant → 20% real-world accuracy (worse).  
Confirmed `rescale=1/255` → 32.5% real-world accuracy (better, use this).

---

## 7. Known Issues & Mitigations

| Issue | Cause | Mitigation |
|-------|-------|-----------|
| ~30% real-world accuracy | Single-signer dataset | MediaPipe pipeline + better dataset |
| M/N/T/L/Y confusion | Visually similar handshapes | Higher confidence threshold (90%) |
| Windows MediaPipe unavailable | Package limitation | TFLite CNN fallback on Windows |
| Frame lag (fixed) | Inference on main thread | `compute()` isolate + 250ms throttle |
| Wrong predictions (fixed) | Hardcoded label array | Runtime JSON label map |
| False captures (fixed) | No confidence gate | 90% × 1.5s capture gate |

---

## 8. Future Work

### Immediate (if time allows)
1. Download `lexset/synthetic-asl-alphabet` → retrain CNN → expect 50-60% real-world
2. Implement MediaPipe Android pipeline → expect 85-95% real-world
3. Run `benchmark_tflite.py` → generate FP16 vs INT8 table for dissertation

### Long-term
- **Word recognition:** WLASL dataset (Li et al., 2020), LSTM/Transformer sequence model
- **Sentence grammar:** ASL grammar ≠ English word order, non-manual markers
- **Skin-tone audit:** `skin-tone-classifier` (Rejón Pina & Ma, 2023) — limited by hand-only images

---

## 9. Harvard Citations
- Sandler, M. et al. (2018) 'MobileNetV2: Inverted Residuals and Linear Bottlenecks', *CVPR 2018*
- Yosinski, J. et al. (2014) 'How transferable are features in deep neural networks?', *NeurIPS 2014*
- Lugaresi, C. et al. (2019) 'MediaPipe: A Framework for Perceiving and Processing Reality', *CVPR Workshop 2019*
- Li, D. et al. (2020) 'Word-level Deep Sign Language Recognition from Video', *WACV 2020*
- Joze, H.R.V. & Koller, O. (2019) 'MS-ASL: A Large-Scale Data Set for ASL', *BMVC 2019*
- Rejón Pina, D. & Ma, C. (2023) *Automatic Facial Skin-Tone Classifier* [Python package]
- grassknoted (2018) *ASL Alphabet* [dataset]. Kaggle. Available at: kaggle.com/datasets/grassknoted/asl-alphabet
- Rasband, D. (2018) *ASL Alphabet Test* [dataset]. Kaggle
- LexSet (2021) *Synthetic ASL Alphabet* [dataset]. Kaggle

---

## 10. Immediate Next Steps (Priority Order)

1. **MediaPipe Android** — Claude Code prompt: implement `google_mlkit_hands` + landmark TFLite service + platform router
2. **Better dataset** — `lexset/synthetic-asl-alphabet` on Kaggle, retrain CNN
3. **Benchmark** — run `benchmark_tflite.py` for dissertation evaluation table
4. **Documentation** — methodology, evaluation, future work chapters
5. **Poster + presentation** — deadline August 7
